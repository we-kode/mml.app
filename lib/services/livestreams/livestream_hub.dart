import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/livestreams/livestream_hub_connection.dart';
import 'package:mml_app/services/livestreams/signalr_livestream_hub_connection.dart';
import 'package:mml_app/types/livestreams/livestream_state.dart';
import 'package:signalr_pure/signalr_pure.dart' show HttpException;

/// Keeps the connection to the livestream hub of the server, while the
/// livestream list is shown or a livestream plays. The server keeps listening
/// sessions only while this connection exists. The connection is renewed with
/// a new access token before the old one expires, without a gap: the new
/// connection is established before the old one is closed.
class LivestreamHubService {
  /// Share of the lifetime of the access token, after which the connection is
  /// renewed.
  static const double renewalShare = 0.8;

  /// Time the connection is kept after the last user released it, so a
  /// change between the list and the player keeps it.
  static const Duration linger = Duration(seconds: 5);

  /// Shortest and longest wait before a failed connection is tried again.
  static const (Duration, Duration) backoff = (
    Duration(seconds: 1),
    Duration(seconds: 30),
  );

  static final LivestreamHubService _instance = LivestreamHubService._(
    SignalRLivestreamHubConnection.create,
    () => ClientService.getInstance().accessTokenExpiresAt,
    () => ClientService.getInstance().refreshToken(),
  );

  final LivestreamHubConnector _connector;
  final DateTime? Function() _tokenExpiresAt;
  final Future<void> Function() _refreshToken;
  final StreamController<(String, LivestreamState)> _statuses =
      StreamController.broadcast();
  final StreamController<(String, LivestreamLevel)> _levels =
      StreamController.broadcast();
  final Map<String, int> _levelUsers = {};

  LivestreamHubConnection? _connection;
  int _users = 0;
  bool _connecting = false;
  Duration _wait = backoff.$1;
  Timer? _retryTimer;
  Timer? _renewalTimer;
  Timer? _lingerTimer;

  LivestreamHubService._(
    this._connector,
    this._tokenExpiresAt,
    this._refreshToken,
  );

  /// Creates a service with the given [connector], expiry of the access token
  /// and token refresh.
  @visibleForTesting
  LivestreamHubService.test(
    this._connector,
    this._tokenExpiresAt,
    this._refreshToken,
  );

  /// Returns the singleton instance of the [LivestreamHubService].
  static LivestreamHubService getInstance() => _instance;

  /// Changed states of livestreams with their ids.
  Stream<(String id, LivestreamState state)> get statusChanges =>
      _statuses.stream;

  /// Loudness of the livestreams subscribed with [subscribeLevels], with their
  /// ids.
  Stream<(String id, LivestreamLevel level)> get levelChanges => _levels.stream;

  /// Whether the hub is connected at the moment.
  bool get isConnected => _connection != null;

  /// Connects to the hub, if no other user did before. Every call needs one
  /// call of [release].
  void retain() {
    _users++;
    _lingerTimer?.cancel();
    _lingerTimer = null;
    if (_connection == null && !_connecting && _retryTimer == null) {
      unawaited(_connect());
    }
  }

  /// Releases the connection. It is closed [linger] after the last user
  /// released it.
  void release() {
    if (_users == 0) {
      return;
    }

    _users--;
    if (_users == 0) {
      _lingerTimer = Timer(linger, _disconnect);
    }
  }

  /// Receives the loudness of the livestream [id] and keeps the connection.
  /// Every call needs one call of [unsubscribeLevels].
  void subscribeLevels(String id) {
    retain();
    _levelUsers[id] = (_levelUsers[id] ?? 0) + 1;
    if (_levelUsers[id] == 1) {
      _sendLevels(_connection, id, subscribe: true);
    }
  }

  /// Stops receiving the loudness of the livestream [id] and releases the
  /// connection.
  void unsubscribeLevels(String id) {
    final users = _levelUsers[id];
    if (users == null) {
      return;
    }

    if (users > 1) {
      _levelUsers[id] = users - 1;
    } else {
      _levelUsers.remove(id);
      _sendLevels(_connection, id, subscribe: false);
    }
    release();
  }

  static void _sendLevels(
    LivestreamHubConnection? connection,
    String id, {
    required bool subscribe,
  }) {
    if (connection == null) {
      return;
    }

    // the server refuses livestreams, which are stopped or not in the groups
    // of the app; the loudness is then not shown
    final sent = subscribe
        ? connection.subscribeLevels(id)
        : connection.unsubscribeLevels(id);
    unawaited(sent.then((_) {}, onError: (Object _) {}));
  }

  Future<void> _connect({bool refreshed = false}) async {
    _connecting = true;
    _retryTimer = null;
    try {
      final connection = await _connector(
        (id, state) => _statuses.add((id, state)),
        _closed,
        (id, level) => _levels.add((id, level)),
      );
      await connection.start();
      if (_users == 0) {
        await connection.stop();
        return;
      }

      final old = _connection;
      _connection = connection;
      for (final id in _levelUsers.keys) {
        _sendLevels(connection, id, subscribe: true);
      }
      await old?.stop();
      _wait = backoff.$1;
      _scheduleRenewal();
    } on HttpException catch (e) {
      if (e.statusCode == 401 && !refreshed) {
        _connecting = false;
        if (await _tryRefresh()) {
          return _connect(refreshed: true);
        }
      }
      _scheduleRetry();
    } catch (_) {
      _scheduleRetry();
    } finally {
      _connecting = false;
    }
  }

  void _closed() {
    _connection = null;
    _renewalTimer?.cancel();
    if (_users > 0 && !_connecting) {
      unawaited(_connect());
    }
  }

  void _scheduleRetry() {
    if (_users == 0 || _connection != null) {
      return;
    }

    _retryTimer = Timer(_wait, () => _connect());
    _wait = Duration(
      milliseconds: min(_wait.inMilliseconds * 2, backoff.$2.inMilliseconds),
    );
  }

  void _scheduleRenewal() {
    _renewalTimer?.cancel();
    final expiresAt = _tokenExpiresAt();
    if (expiresAt == null) {
      return;
    }

    final remaining = expiresAt.difference(DateTime.now());
    _renewalTimer = Timer(remaining * renewalShare, () async {
      if (_users > 0 && await _tryRefresh()) {
        await _connect(refreshed: true);
      }
    });
  }

  Future<bool> _tryRefresh() async {
    try {
      await _refreshToken();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _disconnect() async {
    _lingerTimer = null;
    if (_users > 0) {
      return;
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _renewalTimer?.cancel();
    final connection = _connection;
    _connection = null;
    await connection?.stop();
  }
}

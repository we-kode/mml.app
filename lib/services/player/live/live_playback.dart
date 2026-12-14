import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/services/api.dart';
import 'package:mml_app/services/client.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';
import 'package:mml_app/services/network.dart';
import 'package:mml_app/services/player/live/hls_live_backend.dart';
import 'package:mml_app/services/player/live/live_backend.dart';
import 'package:mml_app/services/player/live/live_exception.dart';
import 'package:mml_app/services/player/live/webrtc_live_backend.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/types/live_failure.dart';
import 'package:mml_app/types/live_playback_state.dart';
import 'package:mml_app/types/live_way.dart';
import 'package:mml_app/types/livestream_state.dart';

/// Plays livestreams in real time with WebRTC and falls back to HLS without
/// telling the listener. After WebRTC failed in a type of network, HLS is
/// tried first there for [hlsPreference]. Breaks and offline livestreams never end the
/// playback: while the listener wants to listen, the playback starts again by
/// itself as soon as the livestream sends.
class LivePlaybackService {
  /// Shortest and longest wait before a failed connection is tried again.
  static const (Duration, Duration) backoff = (
    Duration(seconds: 1),
    Duration(seconds: 30),
  );

  /// Time after which a session is replaced by a new one without a gap,
  /// before the server ends it after 24 hours.
  static const Duration renewal = Duration(hours: 23);

  /// Time during which HLS is tried first in a type of network, after WebRTC
  /// failed there.
  static const Duration hlsPreference = Duration(minutes: 10);

  final LiveBackend Function(LiveWay way) _createBackend;
  final Future<Map<String, String>> Function() _headers;
  final Future<String?> Function() _serverName;
  final Future<void> Function() _refreshToken;
  final LivestreamHubService _hub;
  final NetworkService? _network;
  final DateTime Function() _now;
  final Map<String, DateTime> _hlsPreferredUntil = {};
  final StreamController<LivePlaybackState> _states =
      StreamController.broadcast();

  LivePlaybackState _state = LivePlaybackState.idle;
  Livestream? _livestream;
  LivestreamCapabilities? _capabilities;
  LiveBackend? _backend;
  LiveWay? _way;
  StreamSubscription? _lostSubscription;
  StreamSubscription? _statusSubscription;
  Timer? _retryTimer;
  Timer? _renewalTimer;
  Duration _wait = backoff.$1;
  int _attempt = 0;
  bool _intent = false;

  /// Creates the service with the backends, the server and the hub of the app.
  LivePlaybackService()
    : this.test(
        (way) => way == LiveWay.webRtc ? WebRtcLiveBackend() : HlsLiveBackend(),
        () => ApiService.getInstance().getHeaders(),
        () => SecureStorageService.getInstance().get(
          SecureStorageService.serverNameStorageKey,
        ),
        () => ClientService.getInstance().refreshToken(),
        LivestreamHubService.getInstance(),
        NetworkService.getInstance(),
      );

  /// Creates the service with the given dependencies and clock.
  @visibleForTesting
  LivePlaybackService.test(
    this._createBackend,
    this._headers,
    this._serverName,
    this._refreshToken,
    this._hub,
    this._network, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// Current state of the playback.
  LivePlaybackState get state => _state;

  /// Changes of the [state].
  Stream<LivePlaybackState> get states => _states.stream;

  /// Whether the listener wants to listen, also while the livestream is
  /// connecting or waiting.
  bool get intendsToPlay => _intent;

  /// Way the livestream plays at the moment or null.
  LiveWay? get way => _backend == null ? null : _way;

  /// Time, by which the playback is behind the received audio, e.g. the
  /// buffer of HLS.
  Duration get delay => _backend?.delay ?? Duration.zero;

  /// Plays the [livestream] with the paths of the server [capabilities]. The
  /// playback is only prepared and paused, if [autoPlay] is false.
  Future<void> play(
    Livestream livestream,
    LivestreamCapabilities capabilities, {
    bool autoPlay = true,
  }) async {
    await _close();
    _livestream = livestream;
    _capabilities = capabilities;
    _statusSubscription ??= _hub.statusChanges.listen(_statusChanged);
    _hub.retain();
    if (autoPlay) {
      await resume();
    } else {
      _intent = false;
      _setState(LivePlaybackState.paused);
    }
  }

  /// Starts the playback again at the live edge with a new session.
  Future<void> resume() async {
    if (_livestream == null) {
      return;
    }

    _intent = true;
    unawaited(_network?.acquireLowLatency());
    await _connect();
  }

  /// Pauses the playback. The session is closed, so nothing is received.
  Future<void> pause() async {
    _intent = false;
    await _disconnect();
    unawaited(_network?.releaseLowLatency());
    _setState(LivePlaybackState.paused);
  }

  /// Stops the playback and releases the hub.
  Future<void> stop() async {
    _intent = false;
    await _close();
    await _statusSubscription?.cancel();
    _statusSubscription = null;
    _setState(LivePlaybackState.idle);
  }

  Future<void> _close() async {
    if (_livestream == null) {
      return;
    }

    _livestream = null;
    await _disconnect();
    unawaited(_network?.releaseLowLatency());
    _hub.release();
  }

  Future<void> _disconnect() async {
    _attempt++;
    _retryTimer?.cancel();
    _retryTimer = null;
    _renewalTimer?.cancel();
    _renewalTimer = null;
    await _lostSubscription?.cancel();
    _lostSubscription = null;
    final backend = _backend;
    _backend = null;
    await backend?.stop();
  }

  Future<void> _connect() async {
    await _disconnect();
    final attempt = _attempt;
    _setState(LivePlaybackState.connecting);
    final network = await _network?.networkType() ?? 'other';
    final until = _hlsPreferredUntil[network];
    final preferred = until != null && _now().isBefore(until)
        ? LiveWay.hls
        : LiveWay.webRtc;
    final ways = [preferred, ...LiveWay.values.where((w) => w != preferred)];
    for (final way in ways) {
      final failure = await _start(way, attempt);
      if (attempt != _attempt) {
        return;
      }

      if (failure == null) {
        if (way == LiveWay.webRtc) {
          _hlsPreferredUntil.remove(network);
        } else if (preferred == LiveWay.webRtc) {
          _hlsPreferredUntil[network] = _now().add(hlsPreference);
        }
        _wait = backoff.$1;
        _setState(LivePlaybackState.playing);
        _renewalTimer = Timer(renewal, _renew);
        return;
      }

      if (failure != LiveFailure.network) {
        break;
      }
    }

    _waitAndRetry();
  }

  Future<LiveFailure?> _start(
    LiveWay way,
    int attempt, {
    bool replace = false,
  }) async {
    final livestream = _livestream;
    final capabilities = _capabilities;
    final server = await _serverName();
    if (livestream == null || capabilities == null || server == null) {
      return LiveFailure.network;
    }

    final url = way == LiveWay.webRtc
        ? capabilities.whepUrl(server, livestream.recordId!)
        : capabilities.hlsUrl(server, livestream.recordId!);
    for (var refreshed = false; ; refreshed = true) {
      final backend = _createBackend(way);
      try {
        await backend.start(url, await _headers());
      } on LiveException catch (e) {
        if (e.failure == LiveFailure.unauthorized && !refreshed) {
          try {
            await _refreshToken();
            continue;
          } catch (_) {
            return e.failure;
          }
        }
        return e.failure;
      }

      if (attempt != _attempt) {
        await backend.stop();
        return null;
      }

      final old = replace ? _backend : null;
      await _lostSubscription?.cancel();
      _backend = backend;
      _way = way;
      _lostSubscription = backend.lost.listen((_) => _lost(backend));
      await old?.stop();
      return null;
    }
  }

  Future<void> _renew() async {
    final way = _way;
    if (way == null || !_intent || _backend == null) {
      return;
    }

    if (await _start(way, _attempt, replace: true) == null) {
      _renewalTimer = Timer(renewal, _renew);
    }
  }

  void _lost(LiveBackend backend) {
    if (backend == _backend && _intent) {
      _setState(LivePlaybackState.waiting);
      unawaited(_connect());
    }
  }

  void _waitAndRetry() {
    _setState(LivePlaybackState.waiting);
    _retryTimer = Timer(_wait, () {
      if (_intent) {
        unawaited(_connect());
      }
    });
    _wait = Duration(
      milliseconds: min(_wait.inMilliseconds * 2, backoff.$2.inMilliseconds),
    );
  }

  void _statusChanged((String, LivestreamState) status) {
    final (id, state) = status;
    final livestream = _livestream;
    if (livestream == null || id != livestream.recordId) {
      return;
    }

    livestream.state = state;
    if (_intent && state.isLive && _state == LivePlaybackState.waiting) {
      _wait = backoff.$1;
      unawaited(_connect());
    }
  }

  void _setState(LivePlaybackState state) {
    if (_state != state) {
      _state = state;
      _states.add(state);
    }
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that tells the server, whether the client is online and whether it
/// is listening, while the app is in the foreground or playing. What is played
/// is not sent. The user can hide the status in the settings.
class OnlineStatusService {
  /// Time between two heartbeats. The server treats a client as offline 90
  /// seconds after the last heartbeat.
  static const Duration interval = Duration(seconds: 30);

  /// Instance of the online status service.
  static final OnlineStatusService _instance = OnlineStatusService._(
    _sendToServer,
    SecureStorageService.getInstance(),
  );

  final Future<void> Function(bool? listening) _send;
  final SecureStorageService _store;
  bool? _enabled;
  bool _supported = true;
  bool _foreground = false;
  bool _listening = false;
  bool? _sentListening;
  Timer? _timer;

  OnlineStatusService._(this._send, this._store);

  /// Creates a service, which sends the heartbeat with [send]. A null value
  /// ends the online status.
  @visibleForTesting
  OnlineStatusService.test(this._send, this._store);

  /// Returns the singleton instance of the [OnlineStatusService].
  static OnlineStatusService getInstance() {
    return _instance;
  }

  /// Whether heartbeats are sent periodically.
  @visibleForTesting
  bool get isActive => _timer != null;

  /// Whether the online status is shown to admins. Enabled by default.
  Future<bool> isEnabled() async {
    return _enabled ??= await _store.getFlag(
      StorageKey.showOnlineStatus,
      fallback: true,
    );
  }

  /// Shows or hides the online status. Hiding ends the status on the server
  /// at once.
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    await _store.setFlag(StorageKey.showOnlineStatus, enabled);
    await _update();
  }

  /// Sets whether the app is in the foreground.
  Future<void> setForeground(bool foreground) async {
    _foreground = foreground;
    await _update();
  }

  /// Sets whether the app is playing something.
  Future<void> setListening(bool listening) async {
    _listening = listening;
    await _update();
  }

  Future<void> _update() async {
    final active =
        _supported && await isEnabled() && (_foreground || _listening);
    if (!active) {
      final wasActive = _timer != null;
      _timer?.cancel();
      _timer = null;
      _sentListening = null;
      if (wasActive) {
        await _beat(null);
      }
      return;
    }

    _timer ??= Timer.periodic(interval, (_) => _beat(_listening));
    if (_sentListening != _listening) {
      await _beat(_listening);
    }
  }

  Future<void> _beat(bool? listening) async {
    _sentListening = listening;
    try {
      await _send(listening);
    } on DioException catch (e) {
      if (e.isNotFound) {
        _supported = false;
        _timer?.cancel();
        _timer = null;
      }
    } catch (_) {
      // The next heartbeat tries it again.
    }
  }

  static Future<void> _sendToServer(bool? listening) async {
    await ApiService.getInstance().request(
      '/identity/client/heartbeat',
      data: listening == null ? null : {'listening': listening},
      options: Options(
        method: listening == null ? 'DELETE' : 'POST',
        extra: {ApiService.silentErrorsKey: true},
      ),
    );
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';
import 'package:mml_app/models/client/privacy_choices.dart';
import 'package:mml_app/services/client/online_status.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/player/playback_statistics.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that keeps the answer of the user to the privacy consent and
/// records it and its later changes on the server. As long as the user did not
/// answer, the app shares nothing optional.
class PrivacyConsentService {
  /// Version of the consent text. A higher version asks all users again.
  static const int version = 1;

  /// Instance of the service.
  static final PrivacyConsentService _instance = PrivacyConsentService._(
    SecureStorageService.getInstance(),
    _sendToServer,
    _loadChoices,
    _applyChoices,
  );

  final SecureStorageService _store;
  final Future<void> Function(Map<String, dynamic> consent) _send;
  final Future<PrivacyChoices> Function() _load;
  final Future<void> Function(PrivacyChoices choices) _apply;

  /// Times to wait before the next attempts after failures, e.g. without
  /// connection.
  static const List<Duration> retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];

  int _failures = 0;
  Timer? _retryTimer;
  bool _supported = true;
  bool _sending = false;

  PrivacyConsentService._(this._store, this._send, this._load, this._apply);

  /// Creates a service, which stores the answer in the store, sends it to the
  /// server and loads and applies the choices with the given functions.
  @visibleForTesting
  PrivacyConsentService.test(this._store, this._send, this._load, this._apply);

  /// Returns the singleton instance of the [PrivacyConsentService].
  static PrivacyConsentService getInstance() {
    return _instance;
  }

  /// Whether the user answered the current [version] of the consent.
  Future<bool> isAnswered() async {
    final answered = (await _stored())['version'];
    return answered is int && answered >= version;
  }

  /// Applies the [choices] of the user and records them as answer.
  Future<void> answer(PrivacyChoices choices) async {
    await _apply(choices);
    await _record(version, choices);
  }

  /// Records the current choices, after the user changed one in the settings.
  Future<void> changed() async {
    final answered = (await _stored())['version'];
    if (answered is int) {
      await _record(answered, await _load());
    }
  }

  /// Sends the answer to the server, unless it is already recorded there.
  /// Failed attempts are repeated after the [retryDelays] and with the next
  /// start or resume of the app.
  Future<void> send() {
    _failures = 0;
    return _attempt();
  }

  Future<void> _attempt() async {
    if (!_supported || _sending) {
      return;
    }

    _sending = true;
    _retryTimer?.cancel();
    try {
      var consent = await _stored();
      while (consent['sent'] == false) {
        await _send({...consent}..remove('sent'));
        final current = await _stored();
        if (current['answeredAt'] == consent['answeredAt']) {
          await _store.setJson(StorageKey.privacyConsent, {
            ...current,
            'sent': true,
          });
          return;
        }
        consent = current;
      }
    } on DioException catch (e) {
      // older servers do not record the consent
      _supported = !e.isNotFound;
      if (_supported) {
        _retry();
      }
    } catch (_) {
      _retry();
    } finally {
      _sending = false;
    }
  }

  void _retry() {
    if (_failures < retryDelays.length) {
      _retryTimer = Timer(retryDelays[_failures++], _attempt);
    }
  }

  Future<void> _record(int version, PrivacyChoices choices) async {
    await _store.setJson(StorageKey.privacyConsent, {
      'version': version,
      ...choices.toJson(),
      'answeredAt': DateTime.now().toUtc().toIso8601String(),
      'sent': false,
    });
    unawaited(send());
  }

  Future<Map<String, dynamic>> _stored() =>
      _store.getJson(StorageKey.privacyConsent);

  static Future<PrivacyChoices> _loadChoices() async => PrivacyChoices(
    onlineStatus: await OnlineStatusService.getInstance().isEnabled(),
    favoriteBackup: await FavoriteSyncService.getInstance().isEnabled(),
    settingsBackup:
        (await SettingsSyncService.getInstance().loadState()).enabled,
    statistics: await PlaybackStatisticsService.getInstance().isEnabled(),
  );

  static Future<void> _applyChoices(PrivacyChoices choices) async {
    await OnlineStatusService.getInstance().setEnabled(choices.onlineStatus);
    await FavoriteSyncService.getInstance().setEnabled(choices.favoriteBackup);
    await SettingsSyncService.getInstance().setEnabled(choices.settingsBackup);
    await PlaybackStatisticsService.getInstance().setEnabled(
      choices.statistics,
    );
  }

  static Future<void> _sendToServer(Map<String, dynamic> consent) async {
    await ApiService.getInstance().request(
      '/identity/client/consent',
      data: consent,
      options: Options(
        method: 'POST',
        contentType: Headers.jsonContentType,
        extra: {ApiService.silentErrorsKey: true},
      ),
    );
  }
}

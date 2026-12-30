import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/types/settings/settings_sync_state.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/services/settings/local_settings.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that backs up the chosen categories of the personal settings on the server and applies settings transferred to this client.
///
/// The device is the source of its settings. The server keeps a copy, which an admin can transfer to a new device of the user.
class SettingsSyncService {
  /// Instance of the service.
  static final SettingsSyncService _instance = SettingsSyncService._();

  /// Version of the format of the settings on the server.
  static const int version = 1;

  /// Time the backup setting must stay unchanged before it is applied on the server.
  static const Duration settingDelay = Duration(seconds: 30);

  /// Time to wait after a local change before sending it.
  static const Duration changeDelay = Duration(seconds: 5);

  /// Times to wait before the next attempts after failures.
  static const List<Duration> retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];

  static const String _path = '/media/clientSettings';

  final ApiService _api;
  final SecureStorageService _store;
  final LocalSettingsService _local;
  final Future<bool> Function() _consentAnswered;

  bool _running = false;
  bool _again = false;
  bool _unsupported = false;
  bool _started = false;
  int _failures = 0;
  Timer? _timer;

  SettingsSyncService._([
    ApiService? api,
    SecureStorageService? store,
    LocalSettingsService? local,
    Future<bool> Function()? consentAnswered,
  ]) : _api = api ?? ApiService.getInstance(),
       _store = store ?? SecureStorageService.getInstance(),
       _local = local ?? LocalSettingsService.getInstance(),
       _consentAnswered =
           consentAnswered ??
           (() => PrivacyConsentService.getInstance().isAnswered());

  /// Creates a service, that accesses the server with [api], stores its state in [store] and reads and applies the settings with
  /// [local]. [consentAnswered] returns, whether the user answered the privacy consent.
  @visibleForTesting
  factory SettingsSyncService.withDependencies(
    ApiService api,
    SecureStorageService store,
    LocalSettingsService local,
    Future<bool> Function() consentAnswered,
  ) {
    return SettingsSyncService._(api, store, local, consentAnswered);
  }

  /// Returns the singleton instance of the [SettingsSyncService].
  static SettingsSyncService getInstance() {
    return _instance;
  }

  /// Sends changes of the appearance after a short delay.
  void start() {
    if (!_started) {
      _started = true;
      AppearanceService.getInstance().addListener(changed);
    }
  }

  /// Loads the state of the backup.
  Future<SettingsSyncState> loadState() async =>
      SettingsSyncState.fromJson(await _store.getJson(StorageKey.settingsSync));

  Future<void> _save(SettingsSyncState state) =>
      _store.setJson(StorageKey.settingsSync, state.toJson());

  /// Saves whether the settings are stored on the server. The server is updated, after the setting stayed unchanged for
  /// [settingDelay].
  Future<void> setEnabled(bool enabled) async {
    final state = await loadState();
    state
      ..enabled = enabled
      ..changedAt = DateTime.now();
    await _save(state);
    _failures = 0;
    _schedule(settingDelay);
  }

  /// Saves whether the [category] is stored on the server and sends the change after a short delay.
  Future<void> setCategory(SettingsCategory category, bool enabled) async {
    final state = await loadState();
    enabled
        ? state.categories.add(category)
        : state.categories.remove(category);
    await _save(state);
    changed();
  }

  /// Sends the settings after a short delay, e.g. after the user changed a setting.
  void changed() {
    _failures = 0;
    _schedule(changeDelay);
  }

  /// Synchronizes the settings with the server. Errors are not shown, failed attempts are repeated later.
  Future<void> sync() async {
    if (_unsupported) {
      return;
    }

    if (_running) {
      _again = true;
      return;
    }

    _running = true;
    _timer?.cancel();
    try {
      do {
        _again = false;
        await _sync();
      } while (_again);
      _failures = 0;
    } on DioException catch (e) {
      _handleError(e);
    } catch (_) {
      _retry();
    } finally {
      _running = false;
    }
  }

  Future<void> _sync() async {
    if (!await _consentAnswered()) {
      return;
    }

    final state = await loadState();
    final clientId = await _store.get(StorageKey.clientId);
    if (clientId != state.clientId) {
      // the state of a former registration does not apply to this client, which may already have transferred settings on the server.
      state
        ..clientId = clientId
        ..confirmedEnabled = true
        ..transferRevision = 0;
      await _save(state);
    }

    if (state.enabled != state.confirmedEnabled) {
      final wait = state.changedAt.add(settingDelay).difference(DateTime.now());
      if (wait > Duration.zero) {
        _schedule(wait);
        return;
      }

      if (!state.enabled) {
        await _api.request(_path, options: _options('DELETE'));
      }

      state.confirmedEnabled = state.enabled;
      await _save(state);
    }

    if (!state.enabled) {
      return;
    }

    final server = (await _api.request(_path, options: _options('GET'))).data;
    // decoded again, so nested objects are typed json objects.
    final payload = jsonDecode(jsonEncode(server['payload']));
    final revision = server['transferRevision'] as int;
    if (revision != state.transferRevision) {
      if (payload is Map<String, dynamic>) {
        await _receive(payload, state);
      }
      state.transferRevision = revision;
      await _save(state);
    }

    final local = {
      'version': version,
      'categories': state.categories.map((c) => c.name).toList(),
      'values': await _local.collect(state.categories),
    };
    if (_canonical(local) == _canonical(payload)) {
      return;
    }

    try {
      await _api.request(
        _path,
        data: {'payload': local, 'transferRevision': state.transferRevision},
        options: _options('PUT'),
      );
    } on DioException catch (e) {
      switch (e.response?.statusCode) {
        case HttpStatus.conflict:
          // settings were transferred to this client meanwhile.
          _again = true;
        case HttpStatus.badRequest:
          // rejected settings are not sent again until they change.
          break;
        default:
          rethrow;
      }
    }
  }

  Future<void> _receive(
    Map<String, dynamic> payload,
    SettingsSyncState state,
  ) async {
    final categories = payload['categories'];
    final values = payload['values'];
    if (categories is! List || values is! Map<String, dynamic>) {
      return;
    }

    state.categories = categories.map(SettingsCategory.parse).nonNulls.toSet();
    await _local.apply(values, state.categories);
  }

  /// Encodes [value] with sorted keys, so equal settings are equal regardless of the key order.
  static String _canonical(Object? value) => jsonEncode(_sorted(value));

  static Object? _sorted(Object? value) => switch (value) {
    Map() => {
      for (final key in value.keys.map((k) => '$k').toList()..sort())
        key: _sorted(value[key]),
    },
    List() => value.map(_sorted).toList(),
    _ => value,
  };

  Options _options(String method) => Options(
    method: method,
    contentType: Headers.jsonContentType,
    extra: {ApiService.silentErrorsKey: true},
  );

  void _handleError(DioException e) {
    final status = e.response?.statusCode;
    if (status == HttpStatus.notFound) {
      // the server does not support the backup of settings yet.
      _unsupported = true;
      return;
    }

    if (status == HttpStatus.tooManyRequests) {
      final seconds = int.tryParse(
        e.response?.headers.value('retry-after') ?? '',
      );
      _schedule(Duration(seconds: seconds ?? 60));
      return;
    }

    _retry();
  }

  void _retry() {
    if (_failures < retryDelays.length) {
      _schedule(retryDelays[_failures++]);
    }
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, sync);
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/common/sync_scheduler.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/settings/local_settings.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Fake settings of the device, whose values are plain maps by category.
class _Local extends Fake implements LocalSettingsService {
  Map<String, dynamic> values = {
    for (final category in SettingsCategory.values)
      category.name: {'value': category.name},
  };

  @override
  Future<Map<String, dynamic>> collect(
    Iterable<SettingsCategory> categories,
  ) async => {for (final c in categories) c.name: values[c.name]};

  @override
  Future<void> apply(
    Map<String, dynamic> received,
    Iterable<SettingsCategory> categories,
  ) async {
    for (final c in categories) {
      if (received[c.name] is Map<String, dynamic>) {
        values[c.name] = received[c.name];
      }
    }
  }
}

/// Fake server, which stores the settings like the media service.
class _Server extends Fake implements ApiService {
  final List<({String method, dynamic data})> requests = [];
  Map<String, dynamic>? payload;
  int transferRevision = 0;

  /// Status, which is answered to the next requests.
  int? failWith;

  /// Status, which is answered to the next PUT request only.
  int? failPutWith;

  int count(String method) => requests.where((r) => r.method == method).length;

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) async {
    final method = options!.method!;
    final requestOptions = RequestOptions(path: path);
    requests.add((method: method, data: data));
    final status = failWith ?? (method == 'PUT' ? failPutWith : null);
    if (status != null) {
      if (method == 'PUT') failPutWith = null;
      throw DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: status),
      );
    }

    dynamic answer;
    switch (method) {
      case 'GET':
        // the server returns the stored json with another key order.
        answer = {
          'transferRevision': transferRevision,
          'payload': payload == null ? null : _reversed(payload),
        };
      case 'PUT':
        if (data['transferRevision'] != transferRevision && payload != null) {
          throw DioException(
            requestOptions: requestOptions,
            response: Response(requestOptions: requestOptions, statusCode: 409),
          );
        }
        payload = jsonDecode(jsonEncode(data['payload']));
      case 'DELETE':
        payload = null;
    }

    return Response(requestOptions: requestOptions, data: answer as T);
  }

  static dynamic _reversed(dynamic value) => value is Map
      ? {
          for (final key in value.keys.toList().reversed)
            key: _reversed(value[key]),
        }
      : value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Server server;
  late _Local local;
  late SettingsSyncService service;
  late bool answered;
  final store = SecureStorageService.getInstance();

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.clientId.key: 'client',
    });
    server = _Server();
    local = _Local();
    answered = true;
    service = SettingsSyncService.withDependencies(
      server,
      store,
      local,
      () async => answered,
    );
  });

  test('sends nothing, until the privacy consent is answered', () async {
    answered = false;

    await service.sync();

    expect(server.requests, isEmpty);
  });

  test('uploads all categories by default', () async {
    await service.sync();

    expect(server.payload!['version'], SettingsSyncService.version);
    expect(
      server.payload!['categories'],
      SettingsCategory.values.map((c) => c.name).toList(),
    );
    expect(server.payload!['values']['appearance'], {'value': 'appearance'});
  });

  test('sends nothing, if the settings did not change', () async {
    await service.sync();
    await service.sync();

    expect(server.count('PUT'), 1);
    expect(server.count('GET'), 2);
  });

  test('sends changed settings again', () async {
    await service.sync();
    local.values['list'] = {'value': 'changed'};

    await service.sync();

    expect(server.count('PUT'), 2);
    expect(server.payload!['values']['list'], {'value': 'changed'});
  });

  test('uploads only the chosen categories', () async {
    await service.setCategory(SettingsCategory.sharing, false);

    await service.sync();

    expect(server.payload!['categories'], isNot(contains('sharing')));
    expect((server.payload!['values'] as Map).containsKey('sharing'), isFalse);
  });

  test('applies transferred settings including the categories', () async {
    server
      ..transferRevision = 1
      ..payload = {
        'version': 1,
        'categories': ['appearance', 'unknown'],
        'values': {
          'appearance': {'value': 'transferred'},
          'list': {'value': 'not chosen'},
        },
      };

    await service.sync();

    expect(local.values['appearance'], {'value': 'transferred'});
    expect(local.values['list'], {'value': 'list'});
    final state = await service.loadState();
    expect(state.categories, {SettingsCategory.appearance});
    expect(state.transferRevision, 1);
    // the applied settings are uploaded again without the unknown category.
    expect(server.payload!['categories'], ['appearance']);
  });

  test('loads transferred settings after a conflict', () async {
    server
      ..payload = {'version': 1, 'categories': [], 'values': {}}
      ..failPutWith = 409;
    local.values['appearance'] = {'value': 'local'};

    await service.sync();

    expect(server.count('GET'), 2);
    expect(server.count('PUT'), 2);
  });

  test('ignores revisions of a former registration', () async {
    await store.setJson(StorageKey.settingsSync, {
      'transferRevision': 1,
      'clientId': 'old',
    });
    server
      ..transferRevision = 1
      ..payload = {
        'version': 1,
        'categories': ['appearance'],
        'values': {
          'appearance': {'value': 'transferred'},
        },
      };

    await service.sync();

    expect(local.values['appearance'], {'value': 'transferred'});
    expect((await service.loadState()).clientId, 'client');
  });

  test('turning the backup off deletes the settings on the server', () async {
    await service.sync();
    await store.setJson(StorageKey.settingsSync, {
      ...(await service.loadState()).toJson(),
      'enabled': false,
      'changedAt': DateTime.now()
          .subtract(SyncScheduler.settingDelay)
          .millisecondsSinceEpoch,
    });

    await service.sync();

    expect(server.payload, isNull);
    expect(server.count('DELETE'), 1);
    expect((await service.loadState()).confirmedEnabled, isFalse);
  });

  test('deletes transferred settings of a new registration, if the backup is '
      'off since the former one', () async {
    await store.setJson(StorageKey.settingsSync, {
      'enabled': false,
      'confirmedEnabled': false,
      'clientId': 'old',
    });
    server
      ..transferRevision = 1
      ..payload = {'version': 1, 'categories': [], 'values': {}};

    await service.sync();

    expect(server.payload, isNull);
    expect(server.count('GET'), 0);
  });

  test('waits before applying a changed backup setting', () async {
    await service.setEnabled(false);

    await service.sync();

    expect(server.requests, isEmpty);
    expect((await service.loadState()).confirmedEnabled, isTrue);
  });

  test('stops for the session, if the server has no backup', () async {
    server.failWith = 404;
    await service.sync();
    server.failWith = null;

    await service.sync();

    expect(server.requests.length, 1);
  });
}

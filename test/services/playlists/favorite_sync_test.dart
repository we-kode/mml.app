import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/common/sync_scheduler.dart';
import 'package:mml_app/models/playlists/favorite_change.dart';
import 'package:mml_app/models/playlists/favorite_change_type.dart';
import 'package:mml_app/types/playlists/favorite_sync_state.dart';
import 'package:mml_app/models/playlists/pending_favorite.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';

/// Request sent to the fake server.
typedef _Request = ({
  String method,
  String path,
  dynamic data,
  Map<String, dynamic>? query,
});

/// In-memory database with the favorites of the device.
class _Db extends Fake implements FavoriteDBService {
  /// Lists by uuid with their name and record ids.
  final Map<String, ({String name, List<String> records})> lists = {};
  final List<FavoriteChange> outbox = [];
  final List<PendingFavorite> pending = [];
  final List<({String uuid, String name})> merged = [];
  bool enabled = true;
  bool confirmedEnabled = true;
  DateTime changedAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool uploadPending = true;
  String? uploadListId;
  String? uploadRecordId;
  int transferRevision = 0;
  int _nextId = 1;

  @override
  final StreamController<void> favoritesChanged =
      StreamController<void>.broadcast();

  void add(String uuid, String name, int records) {
    lists[uuid] = (
      name: name,
      records: [
        for (var i = 0; i < records; i++)
          '$uuid-${i.toString().padLeft(5, '0')}',
      ],
    );
  }

  void addChange(FavoriteChange change) => outbox.add(
    FavoriteChange(
      id: _nextId++,
      type: change.type,
      listId: change.listId,
      name: change.name,
      recordId: change.recordId,
      checksum: change.checksum,
      title: change.title,
    ),
  );

  @override
  Future<FavoriteSyncState> loadFavoriteSync() async => FavoriteSyncState(
    enabled: enabled,
    confirmedEnabled: confirmedEnabled,
    changedAt: changedAt,
    uploadPending: uploadPending,
    uploadListId: uploadListId,
    uploadRecordId: uploadRecordId,
    transferRevision: transferRevision,
  );

  @override
  Future confirmFavoriteSync(bool enabled) async {
    if (!enabled) {
      outbox.clear();
    }
    confirmedEnabled = enabled;
    uploadPending = true;
    uploadListId = null;
    uploadRecordId = null;
  }

  @override
  Future<List<FavoriteChange>> favoriteOutbox(int limit) async =>
      outbox.take(limit).toList();

  @override
  Future removeFavoriteOutbox(int lastId) async =>
      outbox.removeWhere((c) => c.id! <= lastId);

  @override
  Future<({String uuid, String name})?> nextFavoriteList(
    String? afterUuid,
  ) async {
    final next = (lists.keys.toList()..sort())
        .where((u) => u.compareTo(afterUuid ?? '') > 0)
        .firstOrNull;
    return next == null ? null : (uuid: next, name: lists[next]!.name);
  }

  @override
  Future<({String uuid, String name})?> favoriteList(String uuid) async =>
      lists.containsKey(uuid) ? (uuid: uuid, name: lists[uuid]!.name) : null;

  @override
  Future<List<FavoriteChange>> favoriteEntriesAfter(
    String uuid,
    String after,
    int limit,
  ) async => (lists[uuid]!.records.toList()..sort())
      .where((r) => r.compareTo(after) > 0)
      .take(limit)
      .map(
        (r) => FavoriteChange(
          type: FavoriteChangeType.addEntry,
          listId: uuid,
          recordId: r,
          checksum: 'c$r',
        ),
      )
      .toList();

  @override
  Future saveFavoriteUpload(String? listId, String? recordId) async {
    uploadPending = listId != null;
    uploadListId = listId;
    uploadRecordId = recordId;
  }

  @override
  Future setFavoriteTransferRevision(int revision) async =>
      transferRevision = revision;

  @override
  Future<bool> mergeFavoriteList(String uuid, String name) async {
    merged.add((uuid: uuid, name: name));
    return false;
  }

  @override
  Future addPendingFavorites(List<PendingFavorite> favorites) async =>
      pending.addAll(favorites);
}

/// Fake server, which stores the received favorites like the media service and fails on demand.
class _Server extends Fake implements ApiService {
  final List<_Request> requests = [];

  /// Applied changes by list uuid: name and record ids.
  final Map<String, ({String? name, Set<String> records})> lists = {};
  int transferRevision = 0;

  /// Lists offered for download after a transfer.
  Map<String, dynamic> transferred = {};

  /// Status, which is answered to the next requests, or -1 for no connection.
  int? failWith;

  /// Number of change requests, which succeed before [failWith] is used.
  int failAfterChanges = 0;

  /// True, if the changes are applied but the answer is lost.
  bool loseAnswer = false;

  /// True, if only change requests fail.
  bool failOnlyChanges = false;

  int get changeRequests =>
      requests.where((r) => r.path == '/media/favorite/changes').length;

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
    final options0 = RequestOptions(path: path);
    requests.add((
      method: options!.method!,
      path: path,
      data: data,
      query: queryParameters,
    ));
    final fails =
        failWith != null &&
        (path == '/media/favorite/changes'
            ? changeRequests > failAfterChanges
            : !failOnlyChanges);
    if (fails && !loseAnswer) {
      throw DioException(
        requestOptions: options0,
        response: failWith == -1
            ? null
            : Response(
                requestOptions: options0,
                statusCode: failWith,
                headers: Headers.fromMap({
                  'retry-after': ['7'],
                }),
              ),
      );
    }

    dynamic answer;
    if (path == '/media/favorite/state') {
      answer = {'transferRevision': transferRevision};
    } else if (path == '/media/favorite/changes') {
      for (final change in data['changes']) {
        final id = change['listId'] as String;
        switch (FavoriteChangeType.of(change['type'] as int)) {
          case FavoriteChangeType.upsertList:
            lists[id] = (
              name: change['name'],
              records: lists[id]?.records ?? <String>{},
            );
          case FavoriteChangeType.deleteList:
            lists.remove(id);
          case FavoriteChangeType.addEntry:
            lists[id]?.records.add(change['recordId'] as String);
          case FavoriteChangeType.removeEntry:
            lists[id]?.records.remove(change['recordId']);
        }
      }
      answer = {'transferRevision': transferRevision};
    } else if (path == '/media/favorite') {
      answer = options.method == 'GET'
          ? {
              'totalCount': transferred.length,
              'items': [
                for (final id in transferred.keys) {'id': id, 'name': 'L$id'},
              ],
            }
          : null;
    } else if (path.endsWith('/entries')) {
      final id = path.split('/')[3];
      final entries = transferred[id] as List;
      final skip = int.parse(queryParameters!['skip']);
      answer = {
        'totalCount': entries.length,
        'items': entries.skip(skip).take(500).toList(),
      };
    }

    if (fails) {
      throw DioException(
        requestOptions: options0,
        type: DioExceptionType.receiveTimeout,
      );
    }

    return Response(requestOptions: options0, data: answer as T);
  }
}

void main() {
  late _Db db;
  late _Server server;
  late FavoriteSyncService service;
  late bool answered;

  setUp(() {
    db = _Db();
    server = _Server();
    answered = true;
    service = FavoriteSyncService.withDependencies(
      db,
      server,
      () async => answered,
    );
  });

  int uploaded(String list) => server.lists[list]?.records.length ?? 0;

  test('sends nothing, until the privacy consent is answered', () async {
    db.add('a', 'A', 3);
    db.enabled = false;
    answered = false;

    await service.sync();

    expect(server.requests, isEmpty);
  });

  group('upload of all favorites', () {
    test('sends large lists in blocks and finishes the upload', () async {
      db.add('a', 'A', 700);
      db.add('b', 'B', 10);

      await service.sync();

      expect(server.changeRequests, 2);
      expect(
        server.requests
            .where((r) => r.path == '/media/favorite/changes')
            .every((r) => (r.data['changes'] as List).length <= 500),
        isTrue,
      );
      expect(uploaded('a'), 700);
      expect(uploaded('b'), 10);
      expect(server.lists['b']!.name, 'B');
      expect(db.uploadPending, isFalse);
    });

    test(
      'continues after an interruption with the last confirmed block',
      () async {
        db.add('a', 'A', 1200);
        server
          ..failWith = -1
          ..failOnlyChanges = true
          ..failAfterChanges = 1;

        await service.sync();

        expect(db.uploadPending, isTrue);
        expect(db.uploadListId, 'a');
        expect(uploaded('a'), 499);

        server.failWith = null;
        await service.sync();

        expect(uploaded('a'), 1200);
        expect(db.uploadPending, isFalse);
        // block 1 and the failed block 2 are not sent again after block 2 succeeded.
        expect(server.changeRequests, 4);
      },
    );

    test(
      'sends a block again, whose answer was lost, without duplicates',
      () async {
        db.add('a', 'A', 10);
        server
          ..failWith = -1
          ..failOnlyChanges = true
          ..loseAnswer = true;

        await service.sync();

        expect(uploaded('a'), 10);
        expect(db.uploadPending, isTrue);

        server
          ..failWith = null
          ..loseAnswer = false;
        await service.sync();

        expect(uploaded('a'), 10);
        expect(db.uploadPending, isFalse);
      },
    );

    test(
      'continues with the next list, if the current list was deleted',
      () async {
        db.add('a', 'A', 3);
        db.add('b', 'B', 3);
        db.uploadListId = 'a';
        db.uploadRecordId = 'a-00000';
        db.lists.remove('a');

        final block = await service.uploadBlock('a', 'a-00000');

        expect(block.changes.first.type, FavoriteChangeType.upsertList);
        expect(block.changes.first.listId, 'b');
        expect(block.changes.length, 4);
        expect(block.listId, isNull);
      },
    );

    test('sends local changes only after the upload finished', () async {
      db.add('a', 'A', 1);
      db.addChange(
        FavoriteChange(
          type: FavoriteChangeType.removeEntry,
          listId: 'a',
          recordId: 'a-00000',
        ),
      );

      await service.sync();

      expect(uploaded('a'), 0);
      expect(db.outbox, isEmpty);
    });
  });

  group('local changes', () {
    setUp(() => db.uploadPending = false);

    test('are sent in blocks and removed after confirmation', () async {
      for (var i = 0; i < 600; i++) {
        db.addChange(
          FavoriteChange(
            type: FavoriteChangeType.upsertList,
            listId: 'l$i',
            name: 'L$i',
          ),
        );
      }

      await service.sync();

      expect(server.changeRequests, 2);
      expect(server.lists.length, 600);
      expect(db.outbox, isEmpty);
    });

    test('stay in the outbox without connection', () async {
      db.addChange(
        FavoriteChange(type: FavoriteChangeType.deleteList, listId: 'a'),
      );
      server.failWith = -1;

      await service.sync();

      expect(db.outbox.length, 1);
    });

    test('rejected by the server are dropped', () async {
      db.addChange(
        FavoriteChange(type: FavoriteChangeType.deleteList, listId: 'a'),
      );
      server
        ..failWith = 400
        ..failOnlyChanges = true;

      await service.sync();

      expect(db.outbox, isEmpty);
    });
  });

  group('setting', () {
    setUp(() => db.uploadPending = false);

    test('is applied only after it stayed unchanged for a while', () async {
      db
        ..enabled = false
        ..changedAt = DateTime.now();

      await service.sync();

      expect(server.requests, isEmpty);
      expect(db.confirmedEnabled, isTrue);
    });

    test('deletes the favorites on the server, when turned off', () async {
      db
        ..enabled = false
        ..changedAt = DateTime.now().subtract(SyncScheduler.settingDelay);
      db.addChange(
        FavoriteChange(type: FavoriteChangeType.deleteList, listId: 'a'),
      );

      await service.sync();

      expect(server.requests.single.method, 'DELETE');
      expect(db.confirmedEnabled, isFalse);
      expect(db.outbox, isEmpty);
    });

    test('uploads all favorites again, when turned on', () async {
      db
        ..confirmedEnabled = false
        ..add('a', 'A', 2);

      await service.sync();

      expect(server.requests.any((r) => r.method == 'DELETE'), isFalse);
      expect(uploaded('a'), 2);
      expect(db.confirmedEnabled, isTrue);
    });

    test('sends nothing, when turned off and confirmed', () async {
      db
        ..enabled = false
        ..confirmedEnabled = false;

      await service.sync();

      expect(server.requests, isEmpty);
    });
  });

  group('server', () {
    setUp(() => db.uploadPending = false);

    test('without favorites stops the synchronization', () async {
      server.failWith = 404;

      await service.sync();
      await service.sync();

      expect(server.requests.length, 1);
    });

    test('limiting the requests does not fail the synchronization', () async {
      server.failWith = 429;

      await service.sync();

      expect(server.requests.length, 1);
    });

    test('transfers are received with their entries', () async {
      server
        ..transferRevision = 2
        ..transferred = {
          'x': [
            for (var i = 0; i < 501; i++)
              {'recordId': 'r$i', 'checksum': 'c$i', 'title': 'T$i'},
          ],
        };

      await service.sync();

      expect(db.merged.single, (uuid: 'x', name: 'Lx'));
      expect(db.pending.length, 501);
      expect(db.pending.first.listId, 'x');
      expect(db.transferRevision, 2);
    });
  });

  test('changes are converted without empty values', () {
    final change = FavoriteChange(
      id: 3,
      type: FavoriteChangeType.removeEntry,
      listId: 'a',
      recordId: 'r',
    );

    expect(change.toJson(), {'type': 4, 'listId': 'a', 'recordId': 'r'});
    expect(FavoriteChange.fromMap({...change.toMap(), 'id': 3}).recordId, 'r');
  });
}

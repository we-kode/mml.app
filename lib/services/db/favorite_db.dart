import 'dart:async';

import 'package:mml_app/models/playlists/favorite_change.dart';
import 'package:mml_app/models/playlists/favorite_change_type.dart';
import 'package:mml_app/types/playlists/favorite_sync_state.dart';
import 'package:mml_app/models/playlists/pending_favorite.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:sqflite/sqflite.dart';

/// Service that stores the synchronization of the favorites with the server in the database.
class FavoriteDBService {
  /// Instance of the service.
  static final FavoriteDBService _instance = FavoriteDBService._();

  /// Notifies about local changes of favorites, which must be sent to the server.
  final StreamController<void> favoritesChanged =
      StreamController<void>.broadcast();

  /// Private constructor of the service.
  FavoriteDBService._();

  /// Returns the singleton instance of the [FavoriteDBService].
  static FavoriteDBService getInstance() {
    return _instance;
  }

  Future<Database> get _database => DBService.getInstance().database;

  /// Stores the [change] within the transaction or database [db] to send it to the server later.
  ///
  /// The change is only stored while the server keeps the favorites. Older changes made obsolete by it are removed.
  Future enqueue(DatabaseExecutor db, FavoriteChange change) async {
    switch (change.type) {
      case FavoriteChangeType.deleteList:
        await db.delete(
          DBService.tFavoriteOutbox,
          where: 'listId = ?',
          whereArgs: [change.listId],
        );
      case FavoriteChangeType.upsertList:
        // keeps the position of the change, so the list is created before its entries.
        final renamed = await db.update(
          DBService.tFavoriteOutbox,
          {'name': change.name},
          where: 'listId = ? AND type = ?',
          whereArgs: [change.listId, FavoriteChangeType.upsertList.value],
        );
        if (renamed > 0) {
          favoritesChanged.add(null);
          return;
        }
      case FavoriteChangeType.addEntry:
      case FavoriteChangeType.removeEntry:
        await db.delete(
          DBService.tFavoriteOutbox,
          where: 'listId = ? AND recordId = ?',
          whereArgs: [change.listId, change.recordId],
        );
    }

    final map = change.toMap();
    await db.rawInsert('''
        INSERT INTO ${DBService.tFavoriteOutbox} (${map.keys.join(', ')})
        SELECT ${List.filled(map.length, '?').join(', ')}
        WHERE EXISTS (SELECT 1 FROM ${DBService.tFavoriteSync} WHERE enabled = 1 OR confirmedEnabled = 1)
      ''', map.values.toList());
    favoritesChanged.add(null);
  }

  /// Loads the synchronization state of the favorites.
  Future<FavoriteSyncState> loadFavoriteSync() async {
    final db = await _database;
    return FavoriteSyncState.fromMap(
      (await db.query(DBService.tFavoriteSync)).first,
    );
  }

  /// Saves, whether the user wants the favorites to be stored on the server.
  Future setFavoriteSyncEnabled(bool enabled) async {
    final db = await _database;
    await db.update(DBService.tFavoriteSync, {
      'enabled': enabled ? 1 : 0,
      'changedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Saves, that the server stores the favorites or that they were deleted on the server.
  ///
  /// Afterwards all favorites must be uploaded again, if they are stored on the server.
  Future confirmFavoriteSync(bool enabled) async {
    final db = await _database;
    await db.transaction((txn) async {
      if (!enabled) {
        await txn.delete(DBService.tFavoriteOutbox);
      }
      await txn.update(DBService.tFavoriteSync, {
        'confirmedEnabled': enabled ? 1 : 0,
        'uploadPending': 1,
        'uploadListId': null,
        'uploadRecordId': null,
      });
    });
  }

  /// Loads up to [limit] of the oldest changes, which are not sent to the server yet.
  Future<List<FavoriteChange>> favoriteOutbox(int limit) async {
    final db = await _database;
    final maps = await db.query(
      DBService.tFavoriteOutbox,
      orderBy: 'id',
      limit: limit,
    );
    return maps.map(FavoriteChange.fromMap).toList();
  }

  /// Removes the sent changes up to the change with [lastId].
  Future removeFavoriteOutbox(int lastId) async {
    final db = await _database;
    await db.delete(
      DBService.tFavoriteOutbox,
      where: 'id <= ?',
      whereArgs: [lastId],
    );
  }

  /// Returns the list with the next uuid after [afterUuid] or the first list, if [afterUuid] is null.
  Future<({String uuid, String name})?> nextFavoriteList(
    String? afterUuid,
  ) async {
    final db = await _database;
    final maps = await db.query(
      DBService.tPlaylists,
      columns: ['uuid', 'name'],
      where: 'uuid > ?',
      whereArgs: [afterUuid ?? ''],
      orderBy: 'uuid',
      limit: 1,
    );
    return maps.isEmpty
        ? null
        : (
            uuid: maps.first['uuid'] as String,
            name: maps.first['name'] as String,
          );
  }

  /// Returns the list with the [uuid] or null, if it does not exist.
  Future<({String uuid, String name})?> favoriteList(String uuid) async {
    final db = await _database;
    final maps = await db.query(
      DBService.tPlaylists,
      columns: ['uuid', 'name'],
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
    return maps.isEmpty
        ? null
        : (
            uuid: maps.first['uuid'] as String,
            name: maps.first['name'] as String,
          );
  }

  /// Returns the playlist with the [uuid] or null, if it does not exist.
  Future<Playlist?> playlistByUuid(String uuid) async {
    final db = await _database;
    final maps = await db.query(
      DBService.tPlaylists,
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
    return maps.isEmpty
        ? null
        : Playlist(
            id: maps.first['id'] as int,
            name: maps.first['name'] as String,
          );
  }

  /// Returns up to [limit] entries of the list [uuid] as changes to add them, ordered by record id and starting after the record id [after].
  Future<List<FavoriteChange>> favoriteEntriesAfter(
    String uuid,
    String after,
    int limit,
  ) async {
    final db = await _database;
    final maps = await db.rawQuery(
      '''
        SELECT r.recordId, r.checksum, r.title FROM ${DBService.tRecords} r
        INNER JOIN ${DBService.tRecordsPlaylists} rp ON rp.recordId = r.recordId
        INNER JOIN ${DBService.tPlaylists} p ON rp.playlistId = p.id
        WHERE p.uuid = ? AND r.recordId > ?
        ORDER BY r.recordId
        LIMIT ?
      ''',
      [uuid, after, limit],
    );
    return maps
        .map(
          (m) => FavoriteChange(
            type: FavoriteChangeType.addEntry,
            listId: uuid,
            recordId: m['recordId'] as String,
            checksum: m['checksum'] as String?,
            title: m['title'] as String?,
          ),
        )
        .toList();
  }

  /// Saves the progress of the upload of all favorites. The upload is finished, if [listId] is null.
  Future saveFavoriteUpload(String? listId, String? recordId) async {
    final db = await _database;
    await db.update(DBService.tFavoriteSync, {
      'uploadPending': listId == null ? 0 : 1,
      'uploadListId': listId,
      'uploadRecordId': recordId,
    });
  }

  /// Saves the last known revision of transfers to this client.
  Future setFavoriteTransferRevision(int revision) async {
    final db = await _database;
    await db.update(DBService.tFavoriteSync, {'transferRevision': revision});
  }

  /// Adds the list of the server to the local lists.
  ///
  /// A local list with the same name takes the [uuid] of the server list. Returns true in this case, because all favorites must be
  /// uploaded again then.
  Future<bool> mergeFavoriteList(String uuid, String name) async {
    final db = await _database;
    return await db.transaction((txn) async {
      if ((await txn.query(
        DBService.tPlaylists,
        where: 'uuid = ?',
        whereArgs: [uuid],
      )).isNotEmpty) {
        return false;
      }

      final sameName = await txn.query(
        DBService.tPlaylists,
        where: 'name = ?',
        whereArgs: [name],
      );
      if (sameName.isEmpty) {
        await txn.insert(DBService.tPlaylists, {'name': name, 'uuid': uuid});
        return false;
      }

      final oldUuid = sameName.first['uuid'] as String;
      await txn.update(
        DBService.tPlaylists,
        {'uuid': uuid},
        where: 'id = ?',
        whereArgs: [sameName.first['id']],
      );
      await txn.update(
        DBService.tFavoritePending,
        {'listId': uuid},
        where: 'listId = ?',
        whereArgs: [oldUuid],
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      await enqueue(
        txn,
        FavoriteChange(type: FavoriteChangeType.deleteList, listId: oldUuid),
      );
      await txn.update(DBService.tFavoriteSync, {
        'uploadPending': 1,
        'uploadListId': null,
        'uploadRecordId': null,
      });
      return true;
    });
  }

  /// Remembers the [favorites] of the server, which are not saved in their local list yet, to download them later.
  Future addPendingFavorites(List<PendingFavorite> favorites) async {
    final db = await _database;
    await db.transaction((txn) async {
      for (final favorite in favorites) {
        final saved = await txn.rawQuery(
          '''
            SELECT 1 FROM ${DBService.tRecordsPlaylists} rp
            INNER JOIN ${DBService.tPlaylists} p ON rp.playlistId = p.id
            INNER JOIN ${DBService.tRecords} r ON rp.recordId = r.recordId
            WHERE p.uuid = ? AND (r.recordId = ? OR r.checksum = ?)
            LIMIT 1
          ''',
          [favorite.listId, favorite.recordId, favorite.checksum],
        );
        if (saved.isEmpty) {
          await txn.insert(
            DBService.tFavoritePending,
            favorite.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  /// Loads the favorites of the server, whose records are not downloaded yet.
  Future<List<PendingFavorite>> pendingFavorites() async {
    final db = await _database;
    final maps = await db.query(DBService.tFavoritePending, orderBy: 'listId');
    return maps.map((m) => PendingFavorite.fromMap(m)).toList();
  }

  /// Forgets the pending [favorite]. If [removeOnServer] is true, the favorite is removed from the server, too.
  Future resolvePendingFavorite(
    PendingFavorite favorite, {
    bool removeOnServer = false,
  }) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(
        DBService.tFavoritePending,
        where: 'listId = ? AND recordId = ?',
        whereArgs: [favorite.listId, favorite.recordId],
      );
      if (removeOnServer) {
        await enqueue(
          txn,
          FavoriteChange(
            type: FavoriteChangeType.removeEntry,
            listId: favorite.listId,
            recordId: favorite.recordId,
          ),
        );
      }
    });
  }
}

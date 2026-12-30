import 'dart:math';

import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/playlists/favorite_change.dart';
import 'package:mml_app/models/playlists/favorite_change_type.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:sqflite/sqflite.dart';

/// Service that stores the playlists and their downloaded records in the database.
class PlaylistDBService {
  /// Instance of the service.
  static final PlaylistDBService _instance = PlaylistDBService._();

  final FavoriteDBService _favorites = FavoriteDBService.getInstance();

  /// Private constructor of the service.
  PlaylistDBService._();

  /// Returns the singleton instance of the [PlaylistDBService].
  static PlaylistDBService getInstance() {
    return _instance;
  }

  Future<Database> get _database => DBService.getInstance().database;

  /// Loads the saved records and returns a list of [OfflineRecords].
  Future<ModelList> load(
    String? filter,
    int? offset,
    int? take,
    int? playlist,
    RecordViewSettings recordViewSettings,
  ) async {
    final db = await _database;

    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
        SELECT p.id as playlistId, p.name as playlistName, r.*, rp.id FROM ${DBService.tRecords} r
        INNER JOIN ${DBService.tRecordsPlaylists} rp ON rp.recordId = r.recordId
        INNER JOIN ${DBService.tPlaylists} p ON rp.playlistId = p.id
        WHERE p.id = ?
        ORDER BY p.name, r.tracknumber, r.title
        LIMIT ? OFFSET ?
    ''',
      [playlist, take ?? 0, offset ?? 0],
    );

    return ModelList(
      List.generate(maps.length, (index) {
        var rec = LocalRecord(
          recordId: maps[index]['recordId'],
          album: maps[index]['album'],
          artist: maps[index]['artist'],
          genre: maps[index]['genre'],
          title: maps[index]['title'],
          trackNumber: maps[index]['tracknumber'],
          language: maps[index]['language'],
          checksum: maps[index]['checksum'],
          duration: double.parse(maps[index]['duration'] ?? '0'),
          cover: maps[index]['cover'],
          playlist: Playlist(
            id: maps[index]['playlistId'],
            name: maps[index]['playlistName'],
          ),
        );
        rec.viewSettings = recordViewSettings;
        return rec;
      }),
      offset ?? 0,
      await _count(
        db,
        '''
          SELECT COUNT(*) FROM ${DBService.tRecords} r
          INNER JOIN ${DBService.tRecordsPlaylists} rp ON rp.recordId = r.recordId
          WHERE rp.playlistId = ?
        ''',
        [playlist],
      ),
    );
  }

  /// Updates existing playlist.
  Future updatePlaylist(Playlist playlist) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.update(
        DBService.tPlaylists,
        playlist.toMap(),
        where: '"id" = ?',
        whereArgs: [playlist.id],
        conflictAlgorithm: ConflictAlgorithm.rollback,
      );
      final uuid = await _playlistUuid(txn, playlist.id!);
      if (uuid != null) {
        await _favorites.enqueue(
          txn,
          FavoriteChange(
            type: FavoriteChangeType.upsertList,
            listId: uuid,
            name: playlist.name,
          ),
        );
      }
    });
  }

  /// creates a new playlist entry.
  Future createPlaylist(Playlist playlist) async {
    final db = await _database;
    await db.transaction((txn) => _insertPlaylist(txn, playlist.name!));
  }

  /// Loads one playlist.
  Future<Playlist> getPlaylist(int playlistId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tPlaylists,
      where: '"id" = ?',
      whereArgs: [playlistId],
      limit: 1,
    );

    if (maps.isEmpty) {
      return Playlist();
    }

    var result = maps.first;
    return Playlist(id: result['id'], name: result['name']);
  }

  /// Loads all available playlists from database.
  Future<ModelList> getPlaylists(String? filter, int? offset, int? take) async {
    final db = await _database;
    const where = '? = 1 OR "name" LIKE ?';
    final whereArgs = [(filter ?? '').isEmpty ? 1 : 0, "%${filter ?? ''}%"];
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tPlaylists,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name',
      limit: take ?? 0,
      offset: offset ?? 0,
    );

    return ModelList(
      List.generate(
        maps.length,
        (index) => Playlist(id: maps[index]['id'], name: maps[index]['name']),
      ),
      offset ?? 0,
      await _count(
        db,
        'SELECT COUNT(*) FROM ${DBService.tPlaylists} WHERE $where',
        whereArgs,
      ),
    );
  }

  Future<int> _count(Database db, String sql, List<Object?> arguments) async =>
      Sqflite.firstIntValue(await db.rawQuery(sql, arguments)) ?? 0;

  /// Adds [record] to [playlists] with given [fileName] of downloaded file.
  Future addRecord(Record record, List<dynamic> playlists) async {
    final db = await _database;
    await db.transaction((txn) => _addRecord(txn, record, playlists));
  }

  Future _addRecord(
    Transaction db,
    Record record,
    List<dynamic> playlists,
  ) async {
    await db.insert(
      DBService.tRecords,
      Map.of({
        'recordId': record.recordId,
        'album': record.album,
        'artist': record.artist,
        'genre': record.genre,
        'title': record.title,
        'tracknumber': record.trackNumber,
        'language': record.language,
        'checksum': record.checksum,
        'duration': record.duration,
        'cover': record.cover,
      }),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    for (var playlist in playlists) {
      final List<Map<String, dynamic>> maps = await db.query(
        DBService.tRecordsPlaylists,
        where: 'recordId = ? AND playlistId = ?',
        whereArgs: [record.recordId, playlist],
      );

      if (maps.isEmpty) {
        await db.insert(
          DBService.tRecordsPlaylists,
          Map.of({'recordId': record.recordId, 'playlistId': playlist}),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        final uuid = await _playlistUuid(db, playlist);
        if (uuid != null) {
          await _favorites.enqueue(
            db,
            FavoriteChange(
              type: FavoriteChangeType.addEntry,
              listId: uuid,
              recordId: record.recordId,
              checksum: record.checksum,
              title: record.title,
            ),
          );
        }
      }
    }
  }

  /// Removes one playlist from playlist.
  Future removeFromPlaylist(String recordId, int playlistId) async {
    final db = await _database;
    await db.transaction((txn) async {
      final removed = await txn.delete(
        DBService.tRecordsPlaylists,
        where: 'recordId = ? AND playlistId = ?',
        whereArgs: [recordId, playlistId],
      );
      final uuid = await _playlistUuid(txn, playlistId);
      if (removed > 0 && uuid != null) {
        await _favorites.enqueue(
          txn,
          FavoriteChange(
            type: FavoriteChangeType.removeEntry,
            listId: uuid,
            recordId: recordId,
          ),
        );
      }
    });
  }

  /// Returns the ids of the playlists, which contain the record [recordId].
  Future<List<int>> playlistIdsOf(String recordId) async {
    final db = await _database;
    final rows = await db.query(
      DBService.tRecordsPlaylists,
      columns: ['playlistId'],
      where: 'recordId = ?',
      whereArgs: [recordId],
    );
    return [for (final row in rows) row['playlistId'] as int];
  }

  /// Checks if one record is in any playlist.
  Future<bool> isInPlaylist(String recordId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tRecordsPlaylists,
      where: 'recordId = ?',
      whereArgs: [recordId],
    );

    return maps.isNotEmpty;
  }

  /// Returns the checksums of the saved records without a cover.
  Future<List<String>> checksumsWithoutCover() async {
    final db = await _database;
    final rows = await db.query(
      DBService.tRecords,
      columns: ['checksum'],
      where: "cover IS NULL OR cover = ''",
    );
    return [for (final row in rows) ?row['checksum'] as String?];
  }

  /// Saves the [covers] of the saved records with the checksums of the keys.
  Future saveCovers(Map<String, String> covers) async {
    final db = await _database;
    final batch = db.batch();
    covers.forEach(
      (checksum, cover) => batch.update(
        DBService.tRecords,
        {'cover': cover},
        where: 'checksum = ?',
        whereArgs: [checksum],
      ),
    );
    await batch.commit(noResult: true);
  }

  /// Removes record.
  Future removeRecord(String recordId) async {
    final db = await _database;
    await db.delete(
      DBService.tRecords,
      where: 'recordId = ?',
      whereArgs: [recordId],
    );
  }

  /// Returns the file name which belongs to the [recordId].
  Future<String?> file(String recordId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tRecords,
      where: 'recordId = ?',
      whereArgs: [recordId],
    );

    return maps.isNotEmpty ? maps.first['checksum'] : null;
  }

  /// Returns the [Record] of the [recordId] from db or null if no record found.
  Future<Record?> getRecord(String recordId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tRecords,
      where: 'recordId = ?',
      whereArgs: [recordId],
    );

    if (maps.isEmpty) {
      return null;
    }

    return _mapRecord(maps.first);
  }

  /// Returns the next or previous [Record] of the [recordId] or null if no record exists.
  ///
  /// Default returns the next record in playlist. if [reverse] is set to true, the previous record will be returned.
  /// [shuffle] configures if the records should be mixed. If [repeat] is set, the playlist will be running in endless
  /// thread until stopped.
  Future<Record?> next(
    String recordId,
    int playlistId, {
    bool reverse = false,
    bool shuffle = false,
    bool repeat = false,
  }) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
        SELECT r.*, p.id as playlistId, p.name as playlistName
        FROM ${DBService.tPlaylists} p
        INNER JOIN ${DBService.tRecordsPlaylists} rp ON rp.playlistId = p.id
        INNER JOIN ${DBService.tRecords} r ON rp.recordId = r.recordId
        WHERE p.id = ?
        ORDER BY r.tracknumber, r.title
    ''',
      [playlistId],
    );

    if (maps.isEmpty) {
      return null;
    }

    final records = List.generate(
      maps.length,
      (index) => _mapRecord(maps[index]),
    );

    if (shuffle) {
      final random = Random();
      return records.elementAt(random.nextInt(records.length));
    }

    final actualIndex = records.indexWhere(
      (element) => element.recordId == recordId,
    );
    if (!reverse) {
      return actualIndex == (records.length - 1)
          ? !repeat
                ? null
                : records.elementAt(0)
          : records.elementAt(actualIndex + 1);
    }

    return actualIndex == 0
        ? !repeat
              ? null
              : records.elementAt(records.length - 1)
        : records.elementAt(actualIndex - 1);
  }

  /// Maps a database [result] to a [Record] object.
  LocalRecord _mapRecord(Map<String, dynamic> result) {
    return LocalRecord(
      recordId: result['recordId'],
      playlist: Playlist(
        id: result['playlistId'],
        name: result['playlistName'],
      ),
      album: result['album'],
      artist: result['artist'],
      duration: double.parse(result['duration'] ?? '0'),
      genre: result['genre'],
      language: result['language'],
      title: result['title'],
      trackNumber: result['tracknumber'],
      checksum: result['checksum'],
      cover: result['cover'],
    );
  }

  /// Get all records by a [playlistId].
  Future<List<LocalRecord>> getRecords(int playlistId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
        SELECT r.*, p.id as playlistId, p.name as playlistName from ${DBService.tRecords} r
        INNER JOIN ${DBService.tRecordsPlaylists} rp ON rp.recordId = r.recordId
        INNER JOIN ${DBService.tPlaylists} p ON rp.playlistId = p.id
        WHERE p.id = ?
        ORDER BY r.tracknumber, r.title
    ''',
      [playlistId],
    );

    return List.generate(maps.length, (index) => _mapRecord(maps[index]));
  }

  /// Deletes one playlist by [playlistId].
  Future removePlaylist(int playlistId) async {
    final db = await _database;
    await db.transaction((txn) async {
      final uuid = await _playlistUuid(txn, playlistId);
      await txn.delete(
        DBService.tPlaylists,
        where: 'id = ?',
        whereArgs: [playlistId],
      );
      if (uuid != null) {
        await txn.delete(
          DBService.tFavoritePending,
          where: 'listId = ?',
          whereArgs: [uuid],
        );
        await _favorites.enqueue(
          txn,
          FavoriteChange(type: FavoriteChangeType.deleteList, listId: uuid),
        );
      }
    });
  }

  /// Creates a new playlist or return one if exists already.
  Future<Playlist> createOrUpdatePlaylist(String entryKey) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tPlaylists,
      where: '"name" = ?',
      whereArgs: [entryKey],
      limit: 1,
    );

    if (maps.isEmpty) {
      var id = await db.transaction((txn) => _insertPlaylist(txn, entryKey));
      return Playlist(name: entryKey, id: id);
    }

    var result = maps.first;
    return Playlist(id: result['id'], name: result['name']);
  }

  String _newUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<int> _insertPlaylist(Transaction txn, String name) async {
    final uuid = _newUuid();
    final id = await txn.insert(DBService.tPlaylists, {
      'name': name,
      'uuid': uuid,
    }, conflictAlgorithm: ConflictAlgorithm.rollback);
    await _favorites.enqueue(
      txn,
      FavoriteChange(
        type: FavoriteChangeType.upsertList,
        listId: uuid,
        name: name,
      ),
    );
    return id;
  }

  Future<String?> _playlistUuid(DatabaseExecutor db, Object playlistId) async {
    final maps = await db.query(
      DBService.tPlaylists,
      columns: ['uuid'],
      where: 'id = ?',
      whereArgs: [playlistId],
    );
    return maps.isEmpty ? null : maps.first['uuid'] as String?;
  }
}

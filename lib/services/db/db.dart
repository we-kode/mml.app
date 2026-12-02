import 'dart:io';

import 'package:mml_app/services/db/migrations/migration.dart';
import 'package:mml_app/services/db/migrations/v1.dart';
import 'package:mml_app/services/db/migrations/v2.dart';
import 'package:mml_app/services/db/migrations/v3.dart';
import 'package:mml_app/services/db/migrations/v5.dart';
import 'package:mml_app/services/db/migrations/v6.dart';
import 'package:mml_app/services/db/migrations/version_4.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Service that opens and migrates the database of the client.
class DBService {
  /// Instance of the service.
  static final DBService _instance = DBService._();

  /// Table name of the playlist table.
  static const String tPlaylists = 'playlists';

  /// Table name of the records table.
  static const String tRecords = 'records';

  /// Table name of the records playlist many-to-many table.
  static const String tRecordsPlaylists = 'records_playlists';

  /// Table name of the records view settings.
  static const String tRecordViewSettings = 'recordViewSettings';

  /// Table name of the id3 tag filters.
  static const String tID3Filters = 'iD3Filters';

  /// Table name of the changes of favorites, which are not sent to the server yet.
  static const String tFavoriteOutbox = 'FavoriteOutbox';

  /// Table name of the favorites from the server, whose records are not downloaded yet.
  static const String tFavoritePending = 'FavoritePending';

  /// Table name of the synchronization state of the favorites.
  static const String tFavoriteSync = 'FavoriteSync';

  /// the database name on device.
  final String _dbName = 'wekode_mml.db';

  /// The database instance.
  Database? _db;

  /// Returns the singleton instance of the [DBService].
  static DBService getInstance() {
    return _instance;
  }

  /// Holds all information for the migrations of the versions of the database.
  final Map<int, DBMigration Function()> _migrations = {
    1: () => V1Migration(),
    2: () => V2Migration(),
    3: () => V3Migration(),
    4: () => V4Migration(),
    5: () => V5Migration(),
    6: () => V6Migration(),
  };

  /// Private constructor of the service.
  DBService._();

  /// Returns the database.
  ///
  /// If the database is not initialized and opened it will be done before returning the instance of the database.
  Future<Database> get database async {
    if (_db != null) return _db!;

    _db = await _initDB();
    return _db!;
  }

  /// Configures the database.
  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Is called on creation of database.
  Future _onCreate(Database db, int version) async {
    if (!_migrations.containsKey(version)) {
      return;
    }
    var batch = db.batch();
    _migrations[version]!().onCreate(batch);
    await batch.commit();
  }

  /// Is called on upgrading the database.
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    var batch = db.batch();
    for (
      var actualVersion = oldVersion + 1;
      actualVersion <= newVersion;
      actualVersion++
    ) {
      _migrations[actualVersion]!().onUpdate(batch);
    }
    await batch.commit();
  }

  /// Inits the database and opens the database.
  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    try {
      await Directory(dbPath).create(recursive: true);
    } catch (_) {}

    return await openDatabase(
      path,
      version: 6,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
      onDowngrade: onDatabaseDowngradeDelete,
    );
  }

  /// Removes all database entries.
  ///
  /// The setting, whether favorites are stored on the server, is kept.
  Future clean() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tRecordsPlaylists);
      await txn.delete(tPlaylists);
      await txn.delete(tRecords);
      await txn.delete(tFavoriteOutbox);
      await txn.delete(tFavoritePending);
      await txn.rawUpdate('''
        UPDATE $tFavoriteSync SET confirmedEnabled = enabled, changedAt = 0, uploadPending = 1,
          uploadListId = NULL, uploadRecordId = NULL, transferRevision = 0
      ''');
    });
  }
}

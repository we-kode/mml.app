import 'package:mml_app/services/db/migrations/migration.dart';
import 'package:mml_app/services/db/migrations/v5.dart';
import 'package:sqflite/sqflite.dart';

/// Version 6 of the database.
class V6Migration implements DBMigration {
  /// SQL expression, which generates a random version 4 uuid.
  static const String uuidExpression = '''lower(
    hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-4' || substr(hex(randomblob(2)), 2) || '-' ||
    substr('89ab', 1 + (abs(random()) % 4), 1) || substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6))
  )''';

  @override
  void onCreate(Batch batch) {
    V5Migration().onCreate(batch);
    onUpdate(batch);
  }

  @override
  void onUpdate(Batch batch) {
    batch.execute('ALTER TABLE Playlists ADD uuid TEXT NULL');
    batch.execute('UPDATE Playlists SET uuid = $uuidExpression');

    batch.execute('''
      CREATE TABLE FavoriteOutbox (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        listId TEXT NOT NULL,
        name TEXT NULL,
        recordId TEXT NULL,
        checksum TEXT NULL,
        title TEXT NULL
    )
    ''');

    batch.execute('''
      CREATE TABLE FavoritePending (
        listId TEXT NOT NULL,
        recordId TEXT NOT NULL,
        checksum TEXT NOT NULL,
        title TEXT NULL,
        PRIMARY KEY (listId, recordId)
    )
    ''');

    batch.execute('''
      CREATE TABLE FavoriteSync (
        id INTEGER DEFAULT 1 PRIMARY KEY,
        enabled INTEGER DEFAULT 1 NOT NULL,
        confirmedEnabled INTEGER DEFAULT 1 NOT NULL,
        changedAt INTEGER DEFAULT 0 NOT NULL,
        uploadPending INTEGER DEFAULT 1 NOT NULL,
        uploadListId TEXT NULL,
        uploadRecordId TEXT NULL,
        transferRevision INTEGER DEFAULT 0 NOT NULL
    )
    ''');
    batch.execute('INSERT INTO FavoriteSync (id) VALUES (1)');
  }
}

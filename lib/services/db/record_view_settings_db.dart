import 'dart:convert';

import 'package:mml_app/extensions/common/bool.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:sqflite/sqflite.dart';

/// Service that stores the view settings and the id3 tag filters of the records in the database.
class RecordViewSettingsDBService {
  /// Instance of the service.
  static final RecordViewSettingsDBService _instance =
      RecordViewSettingsDBService._();

  /// Private constructor of the service.
  RecordViewSettingsDBService._();

  /// Returns the singleton instance of the [RecordViewSettingsDBService].
  static RecordViewSettingsDBService getInstance() {
    return _instance;
  }

  Future<Database> get _database => DBService.getInstance().database;

  /// loads the saved record view settings.
  Future<RecordViewSettings> loadRecordViewSettings() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      DBService.tRecordViewSettings,
    );

    if (maps.isEmpty) {
      final settings = RecordViewSettings();
      await db.insert(
        DBService.tRecordViewSettings,
        settings.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return settings;
    }

    final settings = maps.first;
    return RecordViewSettings(
      genre: (settings['genre'] as int).toBool(),
      album: (settings['album'] as int).toBool(),
      language: (settings['language'] as int).toBool(),
      tracknumber: (settings['tracknumber'] as int).toBool(),
      cover: (settings['cover'] as int).toBool(),
    );
  }

  /// Saves the record view settings.
  Future saveRecordViewSettings(RecordViewSettings settings) async {
    final db = await _database;
    await db.update(
      DBService.tRecordViewSettings,
      settings.toMap(),
      where: '"id" = ?',
      whereArgs: [1],
      conflictAlgorithm: ConflictAlgorithm.rollback,
    );
  }

  /// Saves the ID3 tag [filter] of the [key].
  Future saveID3Filter(String key, String filter) async {
    final db = await _database;
    await db.insert(DBService.tID3Filters, {
      'key': key,
      'filter': filter,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Removes the id3 tag filter. If [key] is provided only the filter of the [key] will be deleted.
  Future clearID3Filter([String key = '']) async {
    final db = await _database;
    if (key.isEmpty) {
      await db.delete(DBService.tID3Filters);
      return;
    }
    await db.delete(DBService.tID3Filters, where: 'key = ?', whereArgs: [key]);
  }

  /// Loads [ID3TagFilter] with saved filters.
  Future<ID3TagFilter> loadID3Filter() async {
    final db = await _database;
    var filters = await db.query(DBService.tID3Filters);
    var date = _getSavedFilter(filters, ID3TagFilters.date);
    return ID3TagFilter(
      albums: _getSavedFilter(filters, ID3TagFilters.albums),
      artists: _getSavedFilter(filters, ID3TagFilters.artists),
      genres: _getSavedFilter(filters, ID3TagFilters.genres),
      languages: _getSavedFilter(filters, ID3TagFilters.languages),
      startDate: date.isEmpty ? null : DateTime.parse(date.first),
      endDate: date.isEmpty ? null : DateTime.parse(date.last),
      inverted: _getSavedFilter(filters, ID3TagFilters.inverted),
    );
  }

  List<String> _getSavedFilter(List<Map<String, Object?>> filters, String key) {
    return List<String>.from(
      jsonDecode(
        (filters.firstWhere(
                  (element) => element['key'] == key,
                  orElse: () => {'key': key, 'filter': '[]'},
                )['filter'] ??
                '[]')
            as String,
      ),
    );
  }
}

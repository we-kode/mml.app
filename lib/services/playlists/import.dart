import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_export.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/records/record.dart';

/// Downloads the [records] into the [playlist] and returns null, if it was
/// cancelled.
typedef DownloadIntoPlaylist = Future<DownloadResult?> Function(
  List<ModelBase?> records,
  Playlist playlist,
);

/// Service handles import of .mml files.
class ImportService {
  /// Instance of the service.
  static final ImportService _instance = ImportService._();

  /// Returns the singleton instance of the [ImportService].
  static ImportService getInstance() {
    return _instance;
  }

  // Service to show messages.
  final MessengerService _messengerService = MessengerService.getInstance();

  /// [RecordService] used to load data for the records upload dialog.
  final RecordService _recordService;

  /// DB service to update settings in db.
  final PlaylistDBService _dbService;

  /// Private constructor of the service.
  ImportService._([RecordService? records, PlaylistDBService? db])
    : _recordService = records ?? RecordService.getInstance(),
      _dbService = db ?? PlaylistDBService.getInstance();

  /// Creates a service, that loads the records with [records] and saves the
  /// playlists with [db].
  @visibleForTesting
  factory ImportService.withDependencies(
    RecordService records,
    PlaylistDBService db,
  ) => ImportService._(records, db);

  /// Imports the playlists in the file at the [path], which is deleted
  /// afterwards, or in the [content] of a file and downloads their records with
  /// [download]. Stops without a result, once [isActive] returns false, e.g.
  /// because the page was closed. Returns the titles of the records, which were
  /// not downloaded.
  Future<List<String>> import({
    String? path,
    String? content,
    required DownloadIntoPlaylist download,
    required bool Function() isActive,
  }) async {
    final notAvailable = <RecordExport>[];
    try {
      final file = path == null || path.isEmpty ? null : File(path);
      final Map<String, dynamic> savedPlaylists = jsonDecode(
        file?.readAsStringSync() ?? content ?? '',
      );
      for (var entryKey in savedPlaylists.keys) {
        var exportedRecords = List.from(savedPlaylists[entryKey])
            .map((entry) => RecordExport.fromJson(entry));
        var checksums = exportedRecords.map((entry) => entry.checksum);
        var playlist = await _dbService.createOrUpdatePlaylist(entryKey);
        var records = await _recordService.getRecordsByChecksum(
          List.from(checksums),
        );
        notAvailable.addAll(
          exportedRecords.where(
            (element) => !records.any(
              (rec) => (rec as Record).checksum == element.checksum,
            ),
          ),
        );

        if (!isActive()) {
          return List.empty();
        }

        final result = await download(records, playlist);
        notAvailable.addAll(
          (result?.failed ?? []).map(
            (r) => RecordExport(checksum: r.checksum, title: r.title),
          ),
        );
        if (result?.interrupted ?? false) {
          break;
        }
      }
      await file?.delete();
    } catch (e) {
      _messengerService.showMessage(_messengerService.notCompatibleFile);
      return List.empty();
    }

    return notAvailable
        .map((e) => e.title ?? e.checksum)
        .nonNulls
        .toSet()
        .toList();
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/playlists/import.dart';
import 'package:mml_app/services/records/record.dart';

/// Records of the server by their checksum.
class _Records extends Fake implements RecordService {
  final Map<String, Record> known;

  _Records(this.known);

  @override
  Future<ModelList> getRecordsByChecksum(
    List<String> checksums, {
    bool silent = false,
  }) async {
    final found = checksums.map((c) => known[c]).nonNulls.toList();
    return ModelList(found, 0, found.length);
  }
}

class _Db extends Fake implements PlaylistDBService {
  final List<String> playlists = [];

  @override
  Future<Playlist> createOrUpdatePlaylist(String entryKey) async {
    playlists.add(entryKey);
    return Playlist(id: playlists.length, name: entryKey);
  }
}

void main() {
  Record record(String checksum) =>
      Record(recordId: checksum, checksum: checksum, title: 'Song $checksum');

  final content = jsonEncode({
    'First': [
      {'checksum': 'a', 'title': 'Song a'},
      {'checksum': 'x', 'title': 'Unknown'},
    ],
    'Second': [
      {'checksum': 'b', 'title': 'Song b'},
    ],
  });

  late _Db db;
  late ImportService service;
  late List<(String?, int)> downloads;

  setUp(() {
    db = _Db();
    downloads = [];
    service = ImportService.withDependencies(
      _Records({'a': record('a'), 'b': record('b')}),
      db,
    );
  });

  Future<DownloadResult?> download(
    List<ModelBase?> records,
    Playlist playlist, [
    DownloadResult? result,
  ]) async {
    downloads.add((playlist.name, records.length));
    return result;
  }

  test('downloads every playlist and returns the missing records', () async {
    final missing = await service.import(
      content: content,
      download: (records, playlist) => download(
        records,
        playlist,
        DownloadResult(failed: [if (playlist.name == 'Second') record('b')]),
      ),
      isActive: () => true,
    );

    expect(downloads, [('First', 1), ('Second', 1)]);
    expect(missing, ['Unknown', 'Song b']);
  });

  test(
    'goes on with the next playlist, when a download was cancelled',
    () async {
      await service.import(
        content: content,
        download: download,
        isActive: () => true,
      );

      expect(downloads, hasLength(2));
    },
  );

  test('stops after an interrupted download', () async {
    await service.import(
      content: content,
      download: (records, playlist) => download(
        records,
        playlist,
        DownloadResult(failed: [], interrupted: true),
      ),
      isActive: () => true,
    );

    expect(downloads, [('First', 1)]);
  });

  test('stops without a result, when the page was closed', () async {
    final missing = await service.import(
      content: content,
      download: download,
      isActive: () => false,
    );

    expect(missing, isEmpty);
    expect(downloads, isEmpty);
    expect(db.playlists, ['First']);
  });

  test('deletes an imported file', () async {
    final folder = Directory.systemTemp.createTempSync('mml_import');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/list.mml')..writeAsStringSync(content);

    await service.import(
      path: file.path,
      download: download,
      isActive: () => true,
    );

    expect(downloads, hasLength(2));
    expect(file.existsSync(), isFalse);
  });
}

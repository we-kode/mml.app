import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/view_models/records/record_playlists.dart';

class _Db extends Fake implements PlaylistDBService {
  final Set<int> playlists = {1, 2};
  bool saved = true;

  @override
  Future removeFromPlaylist(String recordId, int playlistId) async =>
      playlists.remove(playlistId);

  @override
  Future<bool> isInPlaylist(String recordId) async => playlists.isNotEmpty;

  @override
  Future removeRecord(String recordId) async => saved = false;
}

class _Files extends Fake implements FileService {
  final List<String> removed = [];

  @override
  Future remove(String fileName) async => removed.add(fileName);
}

void main() {
  test('deletes the file with the last playlist only', () async {
    final db = _Db();
    final files = _Files();
    final vm = RecordPlaylistsViewModel(db: db, files: files);
    final record = Record(recordId: 'r', checksum: 'c');

    await vm.remove(record, []);
    await vm.remove(record, [1]);
    expect((db.playlists.length, db.saved), (1, true));
    expect(files.removed, isEmpty);

    await vm.remove(record, [2]);
    expect(db.saved, isFalse);
    expect(files.removed, ['c']);
  });
}

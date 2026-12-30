import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/playlists/pending_favorite.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/records/record.dart';
import 'package:mml_app/view_models/playlists/favorite_sync.dart';

class _Db extends Fake implements FavoriteDBService {
  final List<(String, bool)> resolved = [];

  @override
  Future<Playlist?> playlistByUuid(String uuid) async =>
      uuid == 'deleted' ? null : Playlist(id: 1, name: uuid);

  @override
  Future resolvePendingFavorite(
    PendingFavorite favorite, {
    bool removeOnServer = false,
  }) async => resolved.add((favorite.checksum, removeOnServer));
}

class _Records extends Fake implements RecordService {
  @override
  Future<ModelList> getRecordsByChecksum(
    List<String> checksums, {
    bool silent = false,
  }) async {
    final records = [
      for (final checksum in checksums)
        if (checksum != 'gone')
          Record(recordId: 'new-$checksum', checksum: checksum),
    ];
    return ModelList(records, 0, records.length);
  }
}

class _Sync extends Fake implements FavoriteSyncService {}

void main() {
  late _Db db;
  late FavoriteSyncViewModel vm;

  PendingFavorite favorite(String checksum, {String list = 'a', String? id}) =>
      PendingFavorite(
        listId: list,
        recordId: id ?? 'new-$checksum',
        checksum: checksum,
        title: 'Title $checksum',
      );

  setUp(() {
    db = _Db();
    vm = FavoriteSyncViewModel(sync: _Sync(), db: db, records: _Records());
  });

  test('downloads the lists and keeps failed favorites pending', () async {
    final downloads = <(String?, List<String?>)>[];
    final result = await vm.download(
      [
        favorite('1'),
        favorite('2', id: 'old'),
        favorite('failed'),
        favorite('gone'),
        favorite('3', list: 'deleted'),
      ],
      (records, playlist) async {
        downloads.add((playlist.name, [for (final r in records) r.checksum]));
        return DownloadResult(
          failed: records.where((r) => r.checksum == 'failed').toList(),
        );
      },
    );

    expect(downloads, hasLength(1));
    expect(downloads.single.$2, ['1', '2', 'failed']);
    expect(result.notAvailable, ['Title gone']);
    expect(result.incomplete, isTrue);
    expect(db.resolved, [
      ('1', false),
      ('2', true),
      ('gone', true),
      ('3', false),
    ]);
  });

  test('stops, when the download is cancelled or interrupted', () async {
    final pending = [favorite('1'), favorite('2', list: 'b')];
    var result = await vm.download(pending, (_, _) async => null);
    expect(result.incomplete, isTrue);
    expect(db.resolved, isEmpty);

    var calls = 0;
    result = await vm.download(pending, (_, _) async {
      calls++;
      return DownloadResult(interrupted: true);
    });
    expect((calls, result.incomplete), (1, true));
    expect(db.resolved, [('1', false)]);
  });
}

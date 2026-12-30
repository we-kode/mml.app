import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/db/playlist_db.dart';

/// View model of the choice of the playlists, in which records are saved.
class RecordPlaylistsViewModel {
  final PlaylistDBService _db;
  final FileService _files;

  /// Initializes the view model. Other services can be passed for tests.
  RecordPlaylistsViewModel({PlaylistDBService? db, FileService? files})
    : _db = db ?? PlaylistDBService.getInstance(),
      _files = files ?? FileService.getInstance();

  /// Loads the playlists to choose from.
  Future<ModelList> load(String? filter, int? offset, int? take) =>
      _db.getPlaylists(filter, offset, take);

  /// Returns the ids of the playlists, which contain the [record].
  Future<List<int>> playlistsOf(Record record) =>
      _db.playlistIdsOf(record.recordId!);

  /// Removes the [record] from the [playlists]. Its file is deleted, when it
  /// is in no playlist anymore.
  Future<void> remove(Record record, List<int> playlists) async {
    final recordId = record.recordId!;
    for (final id in playlists) {
      await _db.removeFromPlaylist(recordId, id);
    }

    if (playlists.isNotEmpty && !await _db.isInPlaylist(recordId)) {
      await _db.removeRecord(recordId);
      await _files.remove(record.checksum!);
    }
  }

  /// Tells the user, how many of [count] records could not be downloaded.
  void showFailed(DownloadResult result, int count) {
    if (result.completed) {
      return;
    }

    final messenger = MessengerService.getInstance();
    messenger.showMessage(
      messenger.downloadPartlyFailed(result.failed.length, count),
    );
  }
}

import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/records/record.dart';

/// Service that handles the playlist data.
class PlaylistService {
  /// Instance of the record service.
  static final PlaylistService _instance = PlaylistService._();

  /// Private constructor of the service.
  PlaylistService._();

  /// Returns the singleton instance of the [PlaylistService].
  static PlaylistService getInstance() {
    return _instance;
  }

  /// Returns if [recordId] is in one playlist already.
  Future<bool> isFavorite(String? recordId) async {
    return recordId?.isNotEmpty == true
        ? await PlaylistDBService.getInstance().isInPlaylist(recordId!)
        : false;
  }

  /// Loads the covers of saved records without a cover from the server, e.g.
  /// of records saved by versions before covers. Records unknown to the
  /// server or without a cover stay as they are; errors are not shown.
  Future loadMissingCovers() async {
    final db = PlaylistDBService.getInstance();
    final checksums = await db.checksumsWithoutCover();
    for (var i = 0; i < checksums.length; i += FavoriteSyncService.blockSize) {
      final found = await RecordService.getInstance().getRecordsByChecksum(
        checksums.skip(i).take(FavoriteSyncService.blockSize).toList(),
        silent: true,
      );
      await db.saveCovers({
        for (final record in found.whereType<Record>())
          if (record.checksum != null && (record.cover?.isNotEmpty ?? false))
            record.checksum!: record.cover!,
      });
    }
  }
}

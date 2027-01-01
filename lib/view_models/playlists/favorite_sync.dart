import 'dart:async';

import 'package:mml_app/models/playlists/pending_favorite.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/playlists/playlist.dart';
import 'package:mml_app/services/records/record.dart';

/// View model of the synchronization of the favorites, which downloads the
/// favorites transferred to this client.
class FavoriteSyncViewModel {
  final FavoriteSyncService _sync;
  final FavoriteDBService _db;
  final RecordService _records;
  StreamSubscription<void>? _received;

  /// Initializes the view model. Other services can be passed for tests.
  FavoriteSyncViewModel({
    FavoriteSyncService? sync,
    FavoriteDBService? db,
    RecordService? records,
  }) : _sync = sync ?? FavoriteSyncService.getInstance(),
       _db = db ?? FavoriteDBService.getInstance(),
       _records = records ?? RecordService.getInstance();

  /// Starts the synchronization and loads the missing covers of saved
  /// records. [onReceived] is called, when transferred favorites arrive.
  void start(void Function() onReceived) {
    _sync.start();
    _received = _sync.received.stream.listen((_) => onReceived());
    PlaylistService.getInstance().loadMissingCovers().catchError((_) {});
  }

  /// Stops listening for transferred favorites.
  void dispose() => _received?.cancel();

  /// Synchronizes the favorites with the server.
  Future<void> synchronize() => _sync.sync();

  /// Returns the transferred favorites, which are not downloaded yet.
  Future<List<PendingFavorite>> pending() => _db.pendingFavorites();

  /// Shows the [message] to the user.
  void showMessage(String message) =>
      MessengerService.getInstance().showMessage(message);

  /// Downloads the [pending] favorites into their playlists with [download],
  /// which returns null, if it was cancelled. Returns the titles of the
  /// records, which the server no longer has, and whether some are missing.
  /// Favorites, which could not be downloaded, stay pending and are offered
  /// again on the next start.
  Future<({List<String> notAvailable, bool incomplete})> download(
    List<PendingFavorite> pending,
    Future<DownloadResult?> Function(List<Record> records, Playlist playlist)
    download,
  ) async {
    final records = await _load(pending);
    final notAvailable = <String>[];
    var incomplete = false;
    final lists = <String, List<PendingFavorite>>{};
    for (final favorite in pending) {
      lists.putIfAbsent(favorite.listId, () => []).add(favorite);
    }

    for (final entry in lists.entries) {
      final playlist = await _db.playlistByUuid(entry.key);
      final available = entry.value
          .map((f) => records[f.checksum])
          .whereType<Record>()
          .toSet()
          .toList();
      DownloadResult? result;
      if (playlist != null && available.isNotEmpty) {
        result = await download(available, playlist);
        if (result == null) {
          return (notAvailable: notAvailable, incomplete: true);
        }
      }

      final failed = {for (final r in result?.failed ?? <Record>[]) r.checksum};
      for (final favorite in entry.value) {
        final record = records[favorite.checksum];
        if (record != null && failed.contains(favorite.checksum)) {
          incomplete = true;
          continue;
        }

        if (record == null) {
          notAvailable.add(favorite.title ?? favorite.checksum);
        }

        // favorites of records, which were uploaded anew, are saved with the new record id by the download.
        await _db.resolvePendingFavorite(
          favorite,
          removeOnServer: record?.recordId != favorite.recordId,
        );
      }

      if (result?.interrupted ?? false) {
        return (notAvailable: notAvailable, incomplete: true);
      }
    }

    return (notAvailable: notAvailable, incomplete: incomplete);
  }

  Future<Map<String, Record>> _load(List<PendingFavorite> pending) async {
    final records = <String, Record>{};
    final checksums = pending.map((p) => p.checksum).toSet().toList();
    for (var i = 0; i < checksums.length; i += FavoriteSyncService.blockSize) {
      final found = await _records.getRecordsByChecksum(
        checksums.skip(i).take(FavoriteSyncService.blockSize).toList(),
      );
      for (final record in found.whereType<Record>()) {
        records[record.checksum!] = record;
      }
    }
    return records;
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/download_result.dart';
import 'package:mml_app/models/pending_favorite.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/services/db/favorite_db.dart';
import 'package:mml_app/services/favorite_sync.dart';
import 'package:mml_app/services/messenger.dart';
import 'package:mml_app/services/playlist.dart';
import 'package:mml_app/services/record.dart';
import 'package:mml_app/views/playlists/not_downloaded.dart';

/// Observer, which synchronizes the favorites with the server on start and resume and offers to download transferred favorites.
class FavoriteSyncObserver extends StatefulWidget {
  /// Initializes the observer.
  const FavoriteSyncObserver({super.key});

  @override
  FavoriteSyncObserverState createState() => FavoriteSyncObserverState();
}

/// State of the [FavoriteSyncObserver].
class FavoriteSyncObserverState extends State<FavoriteSyncObserver>
    with WidgetsBindingObserver {
  final FavoriteSyncService _sync = FavoriteSyncService.getInstance();
  final FavoriteDBService _db = FavoriteDBService.getInstance();
  bool _offering = false;
  StreamSubscription<void>? _received;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync.start();
    _received = _sync.received.stream.listen((_) => _offerDownload());
    _synchronize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _received?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _synchronize();
    }
  }

  Future _synchronize() async {
    await _sync.sync();
    await _offerDownload();
  }

  Future _offerDownload() async {
    final pending = await _db.pendingFavorites();
    if (_offering || pending.isEmpty || !mounted) {
      return;
    }

    _offering = true;
    final locales = AppLocalizations.of(context)!;
    try {
      final download = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(locales.transferredFavorites),
          content: Text(locales.downloadTransferredFavorites(pending.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(locales.later),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(locales.now),
            ),
          ],
        ),
      );
      if (download != true || !mounted) {
        return;
      }

      final result = await _download(pending);
      if (result.incomplete) {
        MessengerService.getInstance().showMessage(
          locales.favoritesDownloadFailed,
        );
      }

      final notAvailable = result.notAvailable;
      if (notAvailable.isNotEmpty && mounted) {
        await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => NotDownloadedDialog(records: notAvailable),
        );
      }
    } catch (_) {
      MessengerService.getInstance().showMessage(
        locales.favoritesDownloadFailed,
      );
    } finally {
      _offering = false;
    }
  }

  // favorites, which could not be downloaded, stay pending and are offered again on the next start.
  Future<({List<String> notAvailable, bool incomplete})> _download(
    List<PendingFavorite> pending,
  ) async {
    final records = <String, Record>{};
    final checksums = pending.map((p) => p.checksum).toSet().toList();
    for (var i = 0; i < checksums.length; i += FavoriteSyncService.blockSize) {
      final found = await RecordService.getInstance().getRecordsByChecksum(
        checksums.skip(i).take(FavoriteSyncService.blockSize).toList(),
      );
      for (final record in found.whereType<Record>()) {
        records[record.checksum!] = record;
      }
    }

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
        if (!mounted) {
          return (notAvailable: notAvailable, incomplete: true);
        }

        result = await PlaylistService.getInstance().download(
          available,
          context,
          playlist: playlist,
        );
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

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

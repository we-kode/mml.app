import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/async_select_list_dialog.dart';
import 'package:mml_app/models/download_result.dart';
import 'package:mml_app/models/model_base.dart';
import 'package:mml_app/models/playlist.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/messenger.dart';
import 'package:mml_app/views/records/download.dart';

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

  /// Handles the download of [records] and adding them to playlists or to one predefined [playlist].
  ///
  /// Shows how many records could not be downloaded. Returns true, if at least one record was added.
  Future<bool> downloadRecords(
    List<ModelBase?> records,
    BuildContext context, {
    Playlist? playlist,
  }) async {
    final result = await download(records, context, playlist: playlist);
    if (result == null) {
      return false;
    }

    if (!result.completed) {
      final messenger = MessengerService.getInstance();
      messenger.showMessage(
        messenger.downloadPartlyFailed(result.failed.length, records.length),
      );
    }

    return result.failed.length < records.length;
  }

  /// Downloads the [records] and adds them to the selected playlists or to one predefined [playlist].
  ///
  /// Returns null, if no playlist was selected or the download was cancelled.
  Future<DownloadResult?> download(
    List<ModelBase?> records,
    BuildContext context, {
    Playlist? playlist,
  }) async {
    List<dynamic>? selectedPlaylists = playlist != null
        ? [playlist.id]
        : await showDialog(
            barrierDismissible: false,
            context: context,
            builder: (BuildContext context) {
              return AsyncSelectListDialog(
                loadData: ({filter, offset, take}) {
                  return PlaylistDBService.getInstance().getPlaylists(
                    filter,
                    offset,
                    take,
                  );
                },
                initialSelected: const [],
              );
            },
          );

    if (selectedPlaylists == null || selectedPlaylists.isEmpty) {
      return null;
    }

    if (!context.mounted) {
      return null;
    }

    return await showDialog<DownloadResult>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return RecordDownloadDialog(
          records: records,
          playlists: selectedPlaylists,
        );
      },
    );
  }

  /// Returns if [recordId] is in one playlist already.
  Future<bool> isFavorite(String? recordId) async {
    return recordId?.isNotEmpty == true
        ? await PlaylistDBService.getInstance().isInPlaylist(recordId!)
        : false;
  }
}

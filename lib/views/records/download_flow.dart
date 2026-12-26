import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/download_result.dart';
import 'package:mml_app/models/model_base.dart';
import 'package:mml_app/models/playlist.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/file.dart';
import 'package:mml_app/services/messenger.dart';
import 'package:mml_app/views/records/download.dart';

/// Dialogs, with which the user downloads records into playlists: the choice
/// of the playlists and the progress of the download.
abstract final class DownloadFlow {
  /// Handles the download of [records] and adding them to playlists or to one predefined [playlist].
  ///
  /// Shows how many records could not be downloaded. Returns true, if at least one record was added.
  static Future<bool> downloadRecords(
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
  static Future<DownloadResult?> download(
    List<ModelBase?> records,
    BuildContext context, {
    Playlist? playlist,
  }) async {
    List<dynamic>? selectedPlaylists = playlist != null
        ? [playlist.id]
        : await _choose(context, const []);

    if (selectedPlaylists == null || selectedPlaylists.isEmpty) {
      return null;
    }

    if (!context.mounted) {
      return null;
    }

    return _download(context, records, selectedPlaylists);
  }

  /// Lets the user choose the playlists of the saved [record], starting with
  /// the playlists it is in: it is downloaded into newly chosen playlists and
  /// removed from the others. Its file is deleted, when it is in no playlist
  /// anymore. Returns true, if the playlists changed.
  static Future<bool> editPlaylists(Record record, BuildContext context) async {
    final db = PlaylistDBService.getInstance();
    final recordId = record.recordId!;
    final current = await db.playlistIdsOf(recordId);
    if (!context.mounted) {
      return false;
    }

    final selected = await _choose(context, current);
    if (selected == null) {
      return false;
    }

    final removed = current.where((id) => !selected.contains(id)).toList();
    for (final id in removed) {
      await db.removeFromPlaylist(recordId, id);
    }
    if (removed.isNotEmpty && !await db.isInPlaylist(recordId)) {
      await db.removeRecord(recordId);
      await FileService.getInstance().remove(record.checksum!);
    }

    final added = selected.where((id) => !current.contains(id)).toList();
    if (added.isNotEmpty && context.mounted) {
      await _download(context, [record], added);
    }
    return removed.isNotEmpty || added.isNotEmpty;
  }

  static Future<List<dynamic>?> _choose(
    BuildContext context,
    List<dynamic> initial,
  ) => showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) => AsyncSelectListDialog(
      title: AppLocalizations.of(context)!.playerSave,
      loadData: ({filter, offset, take}) =>
          PlaylistDBService.getInstance().getPlaylists(filter, offset, take),
      initialSelected: initial,
    ),
  );

  static Future<DownloadResult?> _download(
    BuildContext context,
    List<ModelBase?> records,
    List<dynamic> selectedPlaylists,
  ) async {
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
}

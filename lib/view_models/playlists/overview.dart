import 'dart:async';
import 'dart:convert';

import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/view_models/player/playing_record.dart';

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/arguments/playlists.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/common/progress_indicator.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/record_export.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/playlists/import.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// View model of the playlist view.
class PlaylistViewModel extends ChangeNotifier with InitOnce, PlayingRecord {
  /// Route of the play list screen.
  static String route = '/playlist';

  late BuildContext _context;

  /// Actual selected playlist.
  late int? playlist;

  /// DB service to update settings in db.
  final PlaylistDBService _dbService = PlaylistDBService.getInstance();

  /// Service that loads the view settings of the records.
  final RecordViewSettingsDBService _settingsDBService =
      RecordViewSettingsDBService.getInstance();

  /// settings for the records view.
  late RecordViewSettings recordViewSettings;

  /// Whether the playlists are shown as grid instead of a list.
  bool grid = false;

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context, int? playlistId) =>
      initOnce(context, () => _initialize(context, playlistId));

  Future<bool> _initialize(BuildContext context, int? playlistId) {
    return Future.microtask(() async {
      if (!context.mounted) {
        return false;
      }

      _context = context;
      playlist = playlistId;
      recordViewSettings = await _settingsDBService.loadRecordViewSettings();
      grid = await SecureStorageService.getInstance().getFlag(
        StorageKey.playlistGrid,
      );
      // receives favorites transferred to this client meanwhile.
      unawaited(FavoriteSyncService.getInstance().sync());
      return true;
    });
  }

  /// Loads the records with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    return playlist == null
        ? _dbService.getPlaylists(filter, offset, take)
        : _dbService.load(filter, offset, take, playlist, recordViewSettings);
  }

  /// Removes the [offlineRecords] from local database and deletes cached file, if record is not available anymore.
  Future deleteRecords(List<ModelBase?> offlineRecords) =>
      withProgress(() async {
        for (var record in offlineRecords) {
          if (record is LocalRecord) {
            await _removeRecord(record);
          } else if (record is Playlist) {
            await _deletePlaylist(record.id!);
          }
        }
      });

  /// Deletes playlist with [playlistId].
  Future deletePlaylist(int playlistId) =>
      withProgress(() => _deletePlaylist(playlistId));

  Future<void> _deletePlaylist(int playlistId) async {
    var records = await _dbService.getRecords(playlistId);
    for (var record in records) {
      await _removeRecord(record);
    }
    await _dbService.removePlaylist(playlistId);
  }

  /// Removes one record from playlist.
  Future _removeRecord(LocalRecord record) async {
    await _dbService.removeFromPlaylist(record.recordId!, record.playlist.id!);

    if (!(await _dbService.isInPlaylist(record.recordId!))) {
      await _dbService.removeRecord(record.recordId!);
      await FileService.getInstance().remove(record.checksum!);
    }
  }

  /// Exports the [offlineRecords] from local database.
  Future exportRecords(List<ModelBase?> offlineRecords) async {
    final box = _context.findRenderObject() as RenderBox?;
    var tempDir = await getTemporaryDirectory();
    Map<String, List<RecordExport>> itemsMap = {};
    for (var item in offlineRecords) {
      if (item is Playlist) {
        var plRecs = await _dbService.getRecords(item.id!);
        for (var lr in plRecs) {
          _writeToMap(itemsMap, lr);
        }
      } else {
        _writeToMap(itemsMap, item as LocalRecord);
      }
    }

    String fileName = exportFileName(itemsMap.keys, DateTime.now());
    String fullPath = "${tempDir.path}/$fileName";
    var file = File(fullPath);
    file = await file.writeAsString(json.encode(itemsMap));
    var xFile = XFile.fromData(
      file.readAsBytesSync(),
      mimeType: 'application/json',
      name: fileName,
      path: fullPath,
    );

    if (!_context.mounted) {
      return;
    }

    final params = ShareParams(
      files: [xFile],
      text: AppLocalizations.of(_context)!.shareFavoritesText,
      sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
    );

    await SharePlus.instance.share(params);
  }

  /// Returns the name of the export file: the name of the list, if exactly one list is exported, otherwise the time [now].
  static String exportFileName(Iterable<String> lists, DateTime now) {
    final name = lists.length == 1
        ? lists.single.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_').trim()
        : '';
    return name.isEmpty || name.startsWith('.')
        ? "${DateFormat('yyyy-MM-dd_HHmmss').format(now)}.mml"
        : '$name.mml';
  }

  void _writeToMap(
    Map<String, List<RecordExport>> itemsMap,
    LocalRecord localRecord,
  ) {
    var export = RecordExport(
      checksum: localRecord.checksum,
      title: localRecord.title,
    );
    itemsMap.update(localRecord.playlist.name!, (values) {
      values.add(export);
      return values.toList();
    }, ifAbsent: () => [export]);
  }

  /// Imports the playlists of the [file], see [ImportService.import].
  Future<List<String>> import(
    PlatformFile file, {
    required DownloadIntoPlaylist download,
    required bool Function() isActive,
  }) async {
    final path = file.path;
    final content = path == null
        ? utf8.decode(await file.readAsBytes(), allowMalformed: true)
        : null;
    if (!isActive()) {
      return [];
    }
    return ImportService.getInstance().import(
      path: path,
      content: content,
      download: download,
      isActive: isActive,
    );
  }

  /// Plays one record.
  void playRecord(ModelBase record, String? filter, ID3TagFilter? subfilter) {
    PlayerService.getInstance().play(record as LocalRecord, filter, subfilter);
  }

  /// Shows the playlists as [value] grid or list and remembers the view.
  Future<void> setGrid(bool value) async {
    grid = value;
    notifyListeners();
    await SecureStorageService.getInstance().setFlag(
      StorageKey.playlistGrid,
      value,
    );
    SettingsSyncService.getInstance().changed();
  }

  /// Loads all playlists matching the [filter].
  Future<List<Playlist>> playlists(String? filter) async => [
    ...(await _dbService.getPlaylists(filter, 0, -1)).whereType<Playlist>(),
  ];

  /// Loads the records of the playlist with the [playlistId] with the view
  /// settings, so their covers are shown.
  Future<List<LocalRecord>> records(int playlistId) async {
    final records = await _dbService.getRecords(playlistId);
    for (final record in records) {
      record.viewSettings = recordViewSettings;
    }
    return records;
  }

  /// Plays the shown playlist or the one with the [playlistId] from its
  /// first record or, with [shuffle], in random order.
  Future<void> playAll({int? playlistId, bool shuffle = false}) async {
    final records = await this.records(playlistId ?? playlist!);
    if (records.isEmpty) {
      return;
    }

    final player = PlayerService.getInstance();
    await player.play(
      shuffle ? (records..shuffle()).first : records.first,
      null,
      null,
    );
    // the audio handler exists only after the first playback
    player.shuffle = shuffle;
  }

  /// navigates to folder of [playlist].
  void navigate(Playlist playlist) async {
    var routerService = RouterService.getInstance();
    await routerService.pushNestedRoute(
      route,
      arguments: PlaylistArguments(
        appBar: FilterAppBar(
          title: playlist.name!,
          enableFilter: true,
          listAction: SelectedItemsAction(
            const Icon(Symbols.delete),
            reload: true,
          ),
          exportAction: ExportAction(),
        ),
        playlist: playlist,
      ),
    );
  }

  /// updates listeners for changes
  void update() {
    notifyListeners();
  }
}

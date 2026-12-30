import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/records/waveform.dart';

/// ViewModel of the uplaod dialog for records.
class RecordsDownloadDialogViewModel extends ChangeNotifier with InitOnce {
  /// The [BuildContext] of this view model.
  late BuildContext _context;

  /// Service to download the files of the records.
  final FileService _files;

  /// Service to save the records in the playlists.
  final PlaylistDBService _db;

  /// Service to save the waveform of the records for offline playback.
  final WaveformService _waveform;

  bool _cancelled = false;

  /// The progress of downloading the current record.
  int downloadProgress = 0;

  /// Name of the record which is current downloading.
  String downloadFileName = '';

  /// Creates the view model, which uses the services [files], [db] and
  /// [waveform] or the default services.
  RecordsDownloadDialogViewModel({
    FileService? files,
    PlaylistDBService? db,
    WaveformService? waveform,
  }) : _files = files ?? FileService.getInstance(),
       _db = db ?? PlaylistDBService.getInstance(),
       _waveform = waveform ?? WaveformService.getInstance();

  /// Initializes the ViewModel and starts the downloading process.
  ///
  /// [records] will be downloaded and added to [playlists]. Repeated calls
  /// return the first result and do not start another download.
  Future<bool> init(
    BuildContext context,
    List<ModelBase?> records,
    List<dynamic> playlists,
  ) => initOnce(context, () => _initialize(context, records, playlists));

  Future<bool> _initialize(
    BuildContext context,
    List<ModelBase?> records,
    List<dynamic> playlists,
  ) async {
    _context = context;
    return Future<bool>.microtask(() {
      _download(records, playlists);
      return true;
    });
  }

  /// Stops the download after the current record. The dialog is closed by the caller.
  void cancel() {
    _cancelled = true;
  }

  /// Downloads the [records] and adds them to the [playlists] and closes the dialog with the [DownloadResult].
  Future _download(List<ModelBase?> records, List<dynamic> playlists) async {
    final nav = Navigator.of(_context);
    final result = await download(records, playlists, locales.unknown);
    if (!_cancelled) {
      nav.pop(result);
    }
  }

  /// Downloads the [records] one after another and adds each downloaded record to the [playlists]. Records already on the device are
  /// added without download.
  ///
  /// A record, which the server refuses, is skipped and the download continues. If the server can not be reached anymore or the
  /// download was cancelled, the download stops and the remaining records are failed. [unknown] is shown as name of records without
  /// title.
  @visibleForTesting
  Future<DownloadResult> download(
    List<ModelBase?> records,
    List<dynamic> playlists,
    String unknown,
  ) async {
    final failed = <Record>[];
    final all = records.cast<Record>();
    for (var i = 0; i < all.length; i++) {
      if (_cancelled) {
        return DownloadResult(failed: [...failed, ...all.skip(i)]);
      }

      final record = all[i];
      downloadFileName = record.title ?? unknown;
      downloadProgress = 0;
      notifyListeners();
      var interrupted = false;
      var refused = false;
      try {
        await _files.download(
          record,
          silent: true,
          onProgress: (count, total) {
            downloadProgress = total > 0 ? ((count / total) * 100).toInt() : 0;
            notifyListeners();
          },
          onError: () => interrupted = true,
        );
      } on DioException catch (e) {
        interrupted = e.response == null;
        refused = !interrupted;
      } catch (_) {
        refused = true;
      }

      if (interrupted) {
        return DownloadResult(
          failed: [...failed, ...all.skip(i)],
          interrupted: true,
        );
      }

      if (refused) {
        failed.add(record);
        continue;
      }

      await _db.addRecord(record, playlists);
      // the waveform is optional, the record plays without it
      try {
        await _waveform.save(record);
      } catch (_) {}
    }

    return DownloadResult(failed: failed);
  }
}

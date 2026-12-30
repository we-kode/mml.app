import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that loads the loudness peaks of records, from which the player
/// draws the waveform.
class WaveformService {
  /// Number of records whose peaks are kept in memory.
  static const int cached = 50;

  static final WaveformService _instance = WaveformService._();

  final ApiService _apiService;

  final FileService _files;

  final Map<String, Future<List<int>?>> _peaks = {};

  final Map<String, List<int>?> _loaded = {};

  WaveformService._([ApiService? apiService, FileService? files])
    : _apiService = apiService ?? ApiService.getInstance(),
      _files = files ?? FileService.getInstance();

  /// Creates a service, that accesses the server with the [apiService] and
  /// the saved records with [files].
  @visibleForTesting
  factory WaveformService.withApi(ApiService apiService, FileService files) =>
      WaveformService._(apiService, files);

  /// Returns the singleton instance of the [WaveformService].
  static WaveformService getInstance() => _instance;

  /// Whether the user chose the plain seek bar, as last read by [peaks].
  bool get plainSeekBar => _plainSeekBar;

  bool _plainSeekBar = false;

  /// Returns the peaks of the [record] from 0 to 255, or null, if the user
  /// chose the plain seek bar or the record has none: servers before the
  /// waveform, a failed measurement or a record saved offline without them.
  /// The peaks of a saved record come from the device.
  Future<List<int>?> peaks(Record record) async {
    _plainSeekBar = await SecureStorageService.getInstance().getFlag(
      StorageKey.plainSeekBar,
    );
    if (_plainSeekBar) {
      return null;
    }

    return _cached(record);
  }

  /// Returns the peaks of the [record], if they are loaded already and the
  /// user did not choose the plain seek bar.
  List<int>? loaded(Record record) =>
      _plainSeekBar ? null : _loaded[record.recordId];

  /// Saves the peaks of the downloaded [record] on the device, so its
  /// waveform shows offline.
  Future<void> save(Record record) => _cached(record);

  Future<List<int>?> _cached(Record record) {
    final recordId = record.recordId!;
    final peaks =
        _peaks.remove(recordId) ??
        _load(record).then((peaks) => _loaded[recordId] = peaks);
    _peaks[recordId] = peaks;
    if (_peaks.length > cached) {
      _loaded.remove(_peaks.keys.first);
      _peaks.remove(_peaks.keys.first);
    }
    return peaks;
  }

  Future<List<int>?> _load(Record record) async {
    final recordId = record.recordId!;
    final saved = await _files.peaks(record);
    if (saved != null) {
      return saved;
    }

    try {
      final response = await _apiService.request(
        '/media/stream/$recordId/peaks',
        options: Options(
          method: 'GET',
          extra: {ApiService.silentErrorsKey: true},
        ),
      );
      final peaks = (response.data as List?)?.cast<int>() ?? const [];
      if (peaks.isEmpty) {
        return null;
      }

      await _files.savePeaks(record, peaks);
      return peaks;
    } on DioException catch (e) {
      // a failed request is asked again with the next playback
      if (!e.isNotFound) {
        _peaks.remove(recordId);
      }
      return null;
    }
  }
}

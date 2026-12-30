import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/player/play_report.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that measures the plays of streamed records and reports them to the
/// anonymous statistics of the server. Records of offline playlists and
/// livestreams are not reported, the server counts the listeners of
/// livestreams itself. Nothing is reported without the consent of the user.
class PlaybackStatisticsService {
  /// Shortest listened time, which counts as a play.
  static const Duration minListened = Duration(seconds: 10);

  /// Largest number of plays sent at once.
  static const int maxBatch = 50;

  /// Instance of the playback statistics service.
  static final PlaybackStatisticsService _instance =
      PlaybackStatisticsService._(
        _sendToServer,
        DateTime.now,
        SecureStorageService.getInstance(),
      );

  final Future<void> Function(List<PlayReport> plays) _send;
  final DateTime Function() _now;
  final SecureStorageService _store;

  /// Finished plays not sent yet and how often sending them failed.
  final List<(PlayReport, int)> _pending = [];

  bool _supported = true;
  bool _sending = false;
  Record? _record;
  DateTime? _startedAt;
  DateTime? _playingSince;
  Duration _listened = Duration.zero;

  PlaybackStatisticsService._(this._send, this._now, this._store);

  /// Creates a service, which sends the plays with [send] and reads the time
  /// from [now] and the consent from the store.
  @visibleForTesting
  PlaybackStatisticsService.test(this._send, this._now, this._store);

  /// Returns the singleton instance of the [PlaybackStatisticsService].
  static PlaybackStatisticsService getInstance() {
    return _instance;
  }

  /// Whether finished plays are reported. Disabled, until the user agrees.
  Future<bool> isEnabled() => _store.getFlag(StorageKey.shareStatistics);

  /// Sets whether finished plays are reported.
  Future<void> setEnabled(bool enabled) =>
      _store.setFlag(StorageKey.shareStatistics, enabled);

  /// Plays not sent yet.
  @visibleForTesting
  List<PlayReport> get pending => [for (final (play, _) in _pending) play];

  /// Starts measuring the play of [record] and finishes the running play.
  /// Records of offline playlists and livestreams are not measured.
  void start(Record? record) {
    unawaited(finish());
    if (record == null ||
        record is LocalRecord ||
        record is Livestream ||
        record.recordId == null) {
      return;
    }

    _record = record;
    _startedAt = _now();
  }

  /// Sets whether the measured record is playing. Only playing time is counted.
  void setPlaying(bool playing) {
    if (_record == null) {
      return;
    }

    final since = _playingSince;
    if (playing && since == null) {
      _playingSince = _now();
    } else if (!playing && since != null) {
      _listened += _now().difference(since);
      _playingSince = null;
    }
  }

  /// Finishes the measured play and sends it, if it lasted at least
  /// [minListened]. [completed] marks a play to the end, [skipped] a skip to
  /// another record.
  Future<void> finish({bool completed = false, bool skipped = false}) async {
    final record = _record;
    if (record == null) {
      return;
    }

    setPlaying(false);
    if (_supported && _listened >= minListened) {
      _pending.add((
        PlayReport(
          recordId: record.recordId!,
          startedAt: _startedAt!,
          listenedSeconds: _listened.inSeconds,
          completed: completed,
          skipped: skipped,
        ),
        0,
      ));
    }

    _record = null;
    _startedAt = null;
    _listened = Duration.zero;
    await flush();
  }

  /// Sends the pending plays or drops them without the consent. Plays, which
  /// could not be sent twice, are dropped. If the server does not support
  /// statistics, nothing is sent anymore until the app is restarted.
  Future<void> flush() async {
    if (!_supported || _sending || _pending.isEmpty) {
      return;
    }

    _sending = true;
    final batch = _pending.take(maxBatch).toList();
    try {
      if (!await isEnabled()) {
        _pending.clear();
        return;
      }

      await _send([for (final (play, _) in batch) play]);
      _pending.removeRange(0, batch.length);
    } on DioException catch (e) {
      if (e.isNotFound) {
        _supported = false;
        _pending.clear();
      } else {
        _pending.replaceRange(0, batch.length, [
          for (final (play, attempts) in batch)
            if (attempts < 1) (play, attempts + 1),
        ]);
      }
    } catch (_) {
      _pending.removeRange(0, batch.length);
    } finally {
      _sending = false;
    }
  }

  static Future<void> _sendToServer(List<PlayReport> plays) async {
    await ApiService.getInstance().request(
      '/media/statistics/report',
      data: [for (final play in plays) play.toJson()],
      options: Options(
        method: 'POST',
        extra: {ApiService.silentErrorsKey: true},
      ),
    );
  }
}

import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';

/// Loudness shown on one frame: the overall level, the levels of the
/// frequency bands and the phase, which moves the rings.
typedef LiveLevelFrame = ({double level, List<double> bands, double phase});

/// Shows the loudness of a livestream played in real time smoothly. Values
/// rise quickly and fall slowly, alike on every frame rate, and follow the
/// playback delayed by its buffer. Without new values the shown loudness
/// falls to silence.
class LiveLevels {
  /// Number of frequency bands sent by the server.
  static const int bandCount = 8;

  /// Share of the distance to a higher value covered per frame at 60 Hz.
  static const double rise = 0.35;

  /// Share of the distance to a lower value covered per frame at 60 Hz.
  static const double fall = 0.08;

  /// Time without new values, after which silence is shown.
  static const Duration staleAfter = Duration(milliseconds: 500);

  static const LivestreamLevel _silence = LivestreamLevel(level: 0);

  final LivestreamHubService _hub;
  final Duration Function() _delay;
  final DateTime Function() _now;
  final Queue<(DateTime, LivestreamLevel)> _received = Queue();
  late final Ticker _ticker;

  /// Loudness of the current frame.
  final ValueNotifier<LiveLevelFrame> frame = ValueNotifier((
    level: 0,
    bands: List.filled(bandCount, 0),
    phase: 0,
  ));

  String? _id;
  StreamSubscription? _subscription;
  LivestreamLevel _target = _silence;
  DateTime _targetAt = DateTime.fromMillisecondsSinceEpoch(0);
  Duration _last = Duration.zero;

  /// Creates the loudness, which is updated on the frames of [vsync] and
  /// follows the playback delayed by the returned duration.
  LiveLevels(
    TickerProvider vsync,
    this._delay, {
    LivestreamHubService? hub,
    @visibleForTesting DateTime Function()? now,
  }) : _hub = hub ?? LivestreamHubService.getInstance(),
       _now = now ?? DateTime.now {
    _ticker = vsync.createTicker(tick);
  }

  /// Receives the loudness of the livestream [id] or, if null, of none, so
  /// the shown loudness falls to silence.
  void listen(String? id) {
    if (id == _id) {
      return;
    }

    _unsubscribe();
    _id = id;
    if (id != null) {
      _hub.subscribeLevels(id);
      _subscription = _hub.levelChanges
          .where((change) => change.$1 == id)
          .listen((change) => _received.add((_now(), change.$2)));
    }

    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  /// Updates the shown loudness to the frame at [elapsed].
  @visibleForTesting
  void tick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final due = _now().subtract(_delay());
    while (_received.isNotEmpty && !_received.first.$1.isAfter(due)) {
      final (at, level) = _received.removeFirst();
      _target = level;
      _targetAt = at;
    }

    if (due.difference(_targetAt) > staleAfter) {
      _target = _silence;
    }

    final current = frame.value;
    final bands = [
      for (var i = 0; i < bandCount; i++)
        ease(
          current.bands[i],
          i < _target.bands.length ? _target.bands[i] : 0,
          seconds,
        ),
    ];
    final level = ease(current.level, _target.level, seconds);
    final silent = level < 0.003 && bands.every((band) => band < 0.003);
    if (_id == null && silent) {
      _ticker.stop();
      frame.value = (
        level: 0,
        bands: List.filled(bandCount, 0),
        phase: current.phase,
      );
      return;
    }

    frame.value = (
      level: level,
      bands: bands,
      phase: current.phase + seconds * 0.72,
    );
  }

  /// Moves [current] towards [target] for the passed [seconds].
  @visibleForTesting
  static double ease(double current, double target, double seconds) {
    final rate = target > current ? rise : fall;
    return current + (target - current) * (1 - pow(1 - rate, seconds * 60));
  }

  void _unsubscribe() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _received.clear();
    _target = _silence;
    if (_id != null) {
      _hub.unsubscribeLevels(_id!);
    }
  }

  /// Stops receiving the loudness and frees the resources.
  void dispose() {
    _unsubscribe();
    _id = null;
    _ticker.dispose();
    frame.dispose();
  }
}

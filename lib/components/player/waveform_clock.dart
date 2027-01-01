import 'dart:math';

/// Time shown by a waveform, which moves on evenly between the positions
/// reported by the player.
class WaveformClock {
  /// A position, that is not reported again, moves on at most that far.
  static const Duration ahead = Duration(milliseconds: 1500);

  /// A smaller difference in milliseconds to a reported position is caught up
  /// evenly within a second instead of a jump.
  static const double catchUp = 1500;

  /// Time to wait, when the waveform does not move on by itself.
  static const Duration idle = Duration(milliseconds: 100);

  final Duration Function() _elapsed;

  // the last known position, the shown one at a time and its rate
  double? _known;

  double _from = 0;

  Duration _fromAt = Duration.zero;

  double _rate = 0;

  /// Initializes the clock, which takes the time from [_elapsed].
  WaveformClock(this._elapsed);

  double _shownAt(Duration now) =>
      _from + (now - _fromAt).inMicroseconds / 1000 * _rate;

  /// Returns the shown position in milliseconds, calculated from the last
  /// [known] one and the time since, while the record is [running] with the
  /// [speed] up to its duration [max].
  double position(
    double known, {
    required bool running,
    required double speed,
    required double max,
  }) {
    final now = _elapsed();
    if (!running) {
      _known = known;
      _from = known;
      _fromAt = now;
      _rate = 0;
      return known;
    }

    if (known != _known || _rate == 0) {
      final shown = _shownAt(now);
      final difference = known - shown;
      _from = shown;
      _fromAt = now;
      _rate = speed + difference / 1000;
      if (_known == null || difference.abs() > catchUp || _rate <= 0) {
        _from = known;
        _rate = speed;
      }
      _known = known;
    }

    return min(_shownAt(now), min(known + ahead.inMilliseconds * speed, max));
  }

  /// Returns the time until the waveform reaches the next device pixel, so
  /// every step takes the same time. The [position] in milliseconds is shown
  /// at the given number of [pixels], [pixelsPerMillisecond] apart.
  Duration untilNextPixel(
    double position, {
    required double pixels,
    required double pixelsPerMillisecond,
  }) {
    // ahead of the last known position, the waveform waits for the next
    final waits = _shownAt(_elapsed()) > position + 1;
    final rate = _rate * pixelsPerMillisecond;
    if (rate <= 0 || waits) {
      return idle;
    }

    final wait = Duration(
      microseconds: max(
        1000,
        ((pixels.floor() + 1 - pixels) / rate * 1000).ceil(),
      ),
    );
    return wait > idle * 10 ? idle : wait;
  }
}

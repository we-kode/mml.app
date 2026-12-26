import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Paints the bars of a waveform over the whole width, starting at the left:
/// the [played] color up to the [progress], the [rest] color after it. The
/// bar at the [progress] blends from one color to the other, while the
/// progress passes its space. Peaks, that do not
/// fit into the width, are joined to the highest of them. With a [count] of
/// bars it paints only the bars from [first] to [last] of a waveform of that
/// many bars, e.g. one part of a scrolled waveform.
class WaveformPainter extends CustomPainter {
  /// Width of the space of one bar with its gap (0.5rem), so fewer, clearly
  /// separated bars fill the width.
  static const double slot = WkdSpace.s2;

  /// Width of one bar (0.25rem).
  static const double bar = WkdSpace.s1;

  /// Peaks of the waveform, each from 0 to 255.
  final List<int> peaks;

  /// Played share of the record, from 0 to 1.
  final double progress;

  /// Color of the played bars.
  final Color played;

  /// Color of the bars not played yet.
  final Color rest;

  /// Color at the end of the waveform, to which the played bars blend from
  /// [played]; one color if not set.
  final Color? playedEnd;

  /// Number of bars of the whole waveform, as many as fit into the width if
  /// not set.
  final int? count;

  /// Index of the first painted bar.
  final int first;

  /// Index after the last painted bar, the last bar of the waveform if not
  /// set.
  final int? last;

  /// Initializes the painter.
  WaveformPainter({
    required this.peaks,
    required this.progress,
    required this.played,
    required this.rest,
    this.playedEnd,
    this.count,
    this.first = 0,
    this.last,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bars = _bars(size);
    final shown = max(1, (last ?? _count(size)) - first);
    final bar = size.width / shown;
    final reached = progress.clamp(0.0, 1.0) * _count(size) - first;
    final whole = reached.floor().clamp(0, shown);
    canvas.drawPath(bars, Paint()..color = rest);
    // the blend runs over the whole waveform, also when only a part is
    // painted
    final end = playedEnd;
    final paint = end == null
        ? (Paint()..color = played)
        : (Paint()
            ..shader = LinearGradient(colors: [played, end]).createShader(
              Rect.fromLTWH(-first * bar, 0, _count(size) * bar, size.height),
            ));
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, whole * bar, size.height));
    canvas.drawPath(bars, paint);
    canvas.restore();

    final passed = reached - whole;
    if (whole < shown && passed > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(whole * bar, 0, bar, size.height));
      canvas.drawPath(
        bars,
        paint..color = paint.color.withValues(alpha: passed.clamp(0.0, 1.0)),
      );
      canvas.restore();
    }
  }

  int _count(Size size) =>
      count ?? max(1, min(peaks.length, size.width ~/ slot));

  // fewer bars than peaks on narrow screens, each the highest of its peaks
  Path _bars(Size size) {
    final path = Path();
    if (peaks.isEmpty) {
      return path;
    }

    final count = _count(size);
    final end = min(count, last ?? count);
    final width = size.width / max(1, end - first);
    final barWidth = min(bar, width * 0.75);
    for (var i = first; i < end; i++) {
      final from = min(peaks.length - 1, i * peaks.length ~/ count);
      final to = max(from + 1, (i + 1) * peaks.length ~/ count);
      final peak = peaks.sublist(from, min(peaks.length, to)).reduce(max);
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset((i - first) * width + width / 2, size.height / 2),
            width: barWidth,
            height: max(barWidth, peak / 255 * size.height),
          ),
          Radius.circular(barWidth / 2),
        ),
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(WaveformPainter old) =>
      old.progress != progress ||
      old.peaks != peaks ||
      old.played != played ||
      old.rest != rest ||
      old.playedEnd != playedEnd ||
      old.count != count ||
      old.first != first ||
      old.last != last;
}

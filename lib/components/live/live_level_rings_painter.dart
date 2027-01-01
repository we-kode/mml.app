import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/services/player/live/live_levels.dart';

/// Paints thin, softly moving rings around its area, each following two
/// frequency bands of a livestream. Silence paints no rings.
class LiveLevelRingsPainter extends CustomPainter {
  /// Number of rings.
  static const int ringCount = 4;

  /// Distance of the first ring to the area.
  static const double gap = 2;

  /// Space of one ring.
  static const double lane = 5;

  /// Loudness to be shown.
  final ValueListenable<LiveLevelFrame> frame;

  /// Color of the rings.
  final Color color;

  /// Initializes the painter, which repaints on every change of [frame].
  LiveLevelRingsPainter(this.frame, this.color) : super(repaint: frame);

  @override
  void paint(Canvas canvas, Size size) {
    final value = frame.value;
    if (value.level < 0.003 && value.bands.every((band) => band < 0.003)) {
      return;
    }

    final center = size.center(Offset.zero);
    final inner = size.shortestSide / 2 + gap;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < ringCount; i++) {
      final band = max(value.bands[2 * i], value.bands[2 * i + 1]);
      final wobble = lane * (0.1 + band * 0.3);
      final radius = inner + lane * (i + 0.2 + band * 0.6);
      final turn = value.phase * (i.isOdd ? -1 : 1) * (1 + i * 0.3) + i * 1.7;
      paint.color = color.withValues(
        alpha: min(1, 0.25 + band * 0.75) * (1 - i * 0.15),
      );
      final path = Path();
      for (var s = 0; s <= 120; s++) {
        final angle = s / 120 * pi * 2;
        final r = radius + wobble * sin(angle * 3 + turn);
        final point = center + Offset(r * cos(angle), r * sin(angle));
        s == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(LiveLevelRingsPainter oldDelegate) =>
      oldDelegate.frame != frame || oldDelegate.color != color;
}

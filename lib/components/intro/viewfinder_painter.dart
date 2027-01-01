import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Paints the four corners of a viewfinder around [frame] in [color] with a
/// [halo] below them, so they stay visible on every camera picture.
class ViewfinderPainter extends CustomPainter {
  /// Area the corners enclose.
  final Rect frame;

  /// Color of the corners.
  final Color color;

  /// Color around the corners.
  final Color halo;

  /// Width of the corners.
  final double width;

  /// Initializes the painter.
  const ViewfinderPainter({
    required this.frame,
    required this.color,
    required this.halo,
    required this.width,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final arm = min(frame.width, frame.height) * 0.22;
    final radius = arm * 0.45;
    final corners = Path();
    for (final (corner, x, y) in [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomLeft, 1.0, -1.0),
      (frame.bottomRight, -1.0, -1.0),
    ]) {
      corners
        ..moveTo(corner.dx, corner.dy + y * arm)
        ..lineTo(corner.dx, corner.dy + y * radius)
        ..arcToPoint(
          corner + Offset(x * radius, 0),
          radius: Radius.circular(radius),
          clockwise: x * y > 0,
        )
        ..lineTo(corner.dx + x * arm, corner.dy);
    }

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas
      ..drawPath(corners, stroke(halo, width * 2))
      ..drawPath(corners, stroke(color, width));
  }

  @override
  bool shouldRepaint(ViewfinderPainter oldDelegate) =>
      frame != oldDelegate.frame ||
      color != oldDelegate.color ||
      halo != oldDelegate.halo ||
      width != oldDelegate.width;
}

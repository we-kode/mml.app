import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Paints an expressive shape: a soft flower with [bloom] 1,
/// which turns into a rounded square with [bloom] 0.
class MorphShapePainter extends CustomPainter {
  static const int _lobes = 8;
  static const double _lobeDepth = 0.07;
  static const double _squareness = 4;
  static const int _steps = 180;

  /// Scales the rounded square, so its corners touch the circle.
  static final double _squareFit = pow(2, 1 / _squareness - 0.5).toDouble();

  /// How much the shape is a flower, from 0 to 1.
  final double bloom;

  /// Rotation of the flower in radians.
  final double rotation;

  /// Color of the shape.
  final Color color;

  /// Initializes the painter.
  const MorphShapePainter({
    required this.bloom,
    required this.rotation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = min(size.width, size.height) / 2;
    final center = size.center(Offset.zero);
    final path = Path();
    for (var step = 0; step <= _steps; step++) {
      final angle = 2 * pi * step / _steps;
      final square =
          _squareFit /
          pow(
            pow(cos(angle).abs(), _squareness) +
                pow(sin(angle).abs(), _squareness),
            1 / _squareness,
          );
      final flower =
          (1 + _lobeDepth * cos(_lobes * (angle - rotation))) /
          (1 + _lobeDepth);
      final point =
          center +
          Offset.fromDirection(
            angle,
            radius * (square + (flower - square) * bloom),
          );
      step == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }

    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(MorphShapePainter oldDelegate) =>
      bloom != oldDelegate.bloom ||
      rotation != oldDelegate.rotation ||
      color != oldDelegate.color;
}

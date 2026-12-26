import 'package:material_ui/material_ui.dart';

/// Paints the QR code of the registration in the intro: the code in [code],
/// the corners of the viewfinder and the scan line at [scan] in [accent].
class IntroScanPainter extends CustomPainter {
  static const int _cells = 11;

  /// Modules of the code outside of the three finder patterns.
  static const List<(int, int)> _modules = [
    (4, 0), (6, 0), (5, 1), (4, 2), (6, 2), (5, 3), //
    (0, 4), (2, 4), (4, 4), (5, 4), (8, 4), (10, 4),
    (1, 5), (3, 5), (6, 5), (7, 5), (9, 5),
    (0, 6), (4, 6), (5, 6), (8, 6), (10, 6),
    (5, 7), (7, 7), (9, 7), (4, 8), (6, 8), (8, 8),
    (5, 9), (7, 9), (10, 9), (4, 10), (6, 10), (8, 10), (9, 10),
  ];

  /// Position of the scan line from the top (0) to the bottom (1).
  final double scan;

  /// Color of the code.
  final Color code;

  /// Color of the viewfinder and the scan line.
  final Color accent;

  /// Initializes the painter.
  const IntroScanPainter({
    required this.scan,
    required this.code,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final cell = side * 0.62 / _cells;
    final origin = size.center(Offset.zero) - Offset(cell, cell) * (_cells / 2);
    final fill = Paint()..color = code;
    final ring = Paint()
      ..color = code
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell * 0.8;

    Rect at(num column, num row, num width, num height) => Rect.fromLTWH(
      origin.dx + column * cell,
      origin.dy + row * cell,
      width * cell,
      height * cell,
    );

    for (final (column, row) in const [(0, 0), (8, 0), (0, 8)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          at(column + 0.4, row + 0.4, 2.2, 2.2),
          Radius.circular(cell * 0.9),
        ),
        ring,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          at(column + 1.05, row + 1.05, 0.9, 0.9),
          Radius.circular(cell * 0.25),
        ),
        fill,
      );
    }

    for (final (column, row) in _modules) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          at(column + 0.12, row + 0.12, 0.76, 0.76),
          Radius.circular(cell * 0.3),
        ),
        fill,
      );
    }

    final frame = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.025
      ..strokeCap = StrokeCap.round;
    final bounds = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side * 0.86,
      height: side * 0.86,
    );
    final arm = side * 0.16;
    for (final corner in [
      bounds.topLeft,
      bounds.topRight,
      bounds.bottomLeft,
      bounds.bottomRight,
    ]) {
      final x = corner.dx == bounds.left ? 1.0 : -1.0;
      final y = corner.dy == bounds.top ? 1.0 : -1.0;
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + y * arm)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx + x * arm, corner.dy),
        frame,
      );
    }

    final line = bounds.deflate(side * 0.06);
    final y = line.top + line.height * scan;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          line.left,
          y - side * 0.008,
          line.right,
          y + side * 0.008,
        ),
        Radius.circular(side * 0.008),
      ),
      Paint()..color = accent,
    );
    final glow = Rect.fromLTRB(
      line.left,
      y - side * 0.08,
      line.right,
      y + side * 0.08,
    );
    canvas.drawRect(
      glow,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0),
            accent.withValues(alpha: 0.16),
            accent.withValues(alpha: 0),
          ],
        ).createShader(glow),
    );
  }

  @override
  bool shouldRepaint(IntroScanPainter oldDelegate) =>
      scan != oldDelegate.scan ||
      code != oldDelegate.code ||
      accent != oldDelegate.accent;
}

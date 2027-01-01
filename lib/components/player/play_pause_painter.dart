import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Paints the play sign at a [pause] of 0, the pause sign at 1 and between
/// both the halves of the play sign turning into the two bars. The bars are
/// drawn lying, so they stand upright, when the sign is turned by a quarter.
class PlayPausePainter extends CustomPainter {
  /// Progress from play (0) to pause (1).
  final double pause;

  /// Color of the sign.
  final Color color;

  /// Initializes the painter.
  const PlayPausePainter({required this.pause, required this.color});

  // corners of the upper and lower half of the play sign pointing right
  static const List<Offset> _playTop = [
    Offset(0.32, 0.22),
    Offset(0.8, 0.5),
    Offset(0.8, 0.5),
    Offset(0.32, 0.5),
  ];
  static const List<Offset> _playBottom = [
    Offset(0.32, 0.5),
    Offset(0.8, 0.5),
    Offset(0.8, 0.5),
    Offset(0.32, 0.78),
  ];

  // corners of the lying bars of the pause sign
  static const List<Offset> _pauseTop = [
    Offset(0.22, 0.27),
    Offset(0.78, 0.27),
    Offset(0.78, 0.42),
    Offset(0.22, 0.42),
  ];
  static const List<Offset> _pauseBottom = [
    Offset(0.22, 0.58),
    Offset(0.78, 0.58),
    Offset(0.78, 0.73),
    Offset(0.22, 0.73),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon(_corners(_playTop, _pauseTop, size), true)
      ..addPolygon(_corners(_playBottom, _pauseBottom, size), true);
    // the round outline softens the corners like the rounded symbols
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = size.shortestSide * 0.06,
    );
  }

  List<Offset> _corners(List<Offset> play, List<Offset> pause, Size size) => [
    for (var i = 0; i < play.length; i++)
      Offset(
        lerpDouble(play[i].dx, pause[i].dx, this.pause)! * size.width,
        lerpDouble(play[i].dy, pause[i].dy, this.pause)! * size.height,
      ),
  ];

  @override
  bool shouldRepaint(PlayPausePainter old) =>
      old.pause != pause || old.color != color;
}

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_level_rings_painter.dart';
import 'package:mml_app/services/player/live/live_levels.dart';

/// Shows the loudness of a livestream as rings around [child], e.g. the play
/// button. The rings reach beyond the area of [child].
class LiveLevelRings extends StatelessWidget {
  /// Loudness to be shown.
  final ValueListenable<LiveLevelFrame> frame;

  /// Widget, around which the rings are shown.
  final Widget child;

  /// Initializes the rings.
  const LiveLevelRings({super.key, required this.frame, required this.child});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: LiveLevelRingsPainter(
      frame,
      Theme.of(context).colorScheme.primary,
    ),
    child: child,
  );
}

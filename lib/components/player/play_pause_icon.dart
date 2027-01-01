import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/play_pause_painter.dart';
import 'package:mml_app/theme/wkd_motion.dart';

/// Sign of play or pause in the size and color of the icon theme. When
/// [playing] changes, the sign turns by a quarter, while the play sign parts
/// into the pause bars or the bars join to the play sign.
class PlayPauseIcon extends StatelessWidget {
  /// Whether the pause sign is shown.
  final bool playing;

  /// Initializes the sign.
  const PlayPauseIcon({super.key, required this.playing});

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size ?? 24;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: playing ? 1 : 0),
      duration: WkdMotion.of(context, WkdMotion.medium),
      curve: WkdMotion.change,
      builder: (context, pause, _) => Transform.rotate(
        angle: pause * pi / 2,
        child: CustomPaint(
          size: Size.square(size),
          painter: PlayPausePainter(
            pause: pause,
            color: icon.color ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

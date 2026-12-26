import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_progress_line.dart';
import 'package:mml_app/components/player/waveform_painter.dart';
import 'package:mml_app/services/player/player.dart';

/// Progress of the played record, which flies between the line of the mini
/// player and the seek bar of the full player. While it flies, the line grows
/// into the waveform of the [peaks] at the played position.
class PlayerProgressHero extends StatelessWidget {
  /// Tag shared by the progress of both players.
  static const Object tag = 'playerProgress';

  /// Loudness of the record drawn as waveform in the full player, a line if
  /// not set.
  final List<int>? peaks;

  /// Space at the left and right of the line within the [child].
  final double inset;

  /// The progress shown, while it does not fly.
  final Widget child;

  /// Initializes the progress.
  const PlayerProgressHero({
    super.key,
    required this.child,
    this.peaks,
    this.inset = 0,
  });

  @override
  Widget build(BuildContext context) =>
      Hero(tag: tag, flightShuttleBuilder: _shuttle, child: child);

  static Widget _shuttle(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = fromContext
        .findAncestorWidgetOfExactType<PlayerProgressHero>()!;
    final to = toContext.findAncestorWidgetOfExactType<PlayerProgressHero>()!;
    // the animation runs from the mini player to the full player, also back
    final (mini, full, fullContext) = direction == HeroFlightDirection.push
        ? (from, to, toContext)
        : (to, from, fromContext);
    final colors = Theme.of(fullContext).colorScheme;
    final state = PlayerService.getInstance().playerState;
    final duration = state?.currentRecord?.duration ?? 0;
    final progress = duration > 0
        ? ((state?.position.value ?? 0) / duration).clamp(0.0, 1.0)
        : 0.0;
    final peaks = full.peaks;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: lerpDouble(mini.inset, full.inset, t)!,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: peaks == null ? 1 : 1 - t,
                child: Center(
                  child: Theme(
                    data: Theme.of(fullContext),
                    child: PlayerProgressLine(progress: progress),
                  ),
                ),
              ),
              if (peaks != null)
                Opacity(
                  opacity: t,
                  child: CustomPaint(
                    painter: WaveformPainter(
                      peaks: peaks,
                      progress: progress,
                      played: colors.primary,
                      playedEnd: colors.tertiary,
                      rest: colors.outlineVariant,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_cover_hero.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Cover in the full player, a little smaller than its area, so the player
/// breathes. Every cover glows softly in its own color, a placeholder in the
/// one of the app.
class PlayerCover extends StatelessWidget {
  /// The played record.
  final Record? record;

  /// Initializes the cover.
  const PlayerCover({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.88,
        heightFactor: 0.88,
        child: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              duration: WkdMotion.of(context, WkdMotion.medium),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(WkdShape.extraLarge),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.3),
                    blurRadius: WkdSpace.s16,
                  ),
                ],
              ),
              child: PlayerCoverHero(
                record: record,
                radius: WkdShape.extraLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

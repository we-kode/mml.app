import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:provider/provider.dart';

/// Playback speed of the player, which a tap raises: a quiet label at the
/// normal speed, a filled pill at any other speed. The pill keeps its place
/// and height, only its width and color change.
class PlayerSpeedButton extends StatelessWidget {
  /// Initializes the button.
  const PlayerSpeedButton({super.key});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final speed = context.select<PlayerState, double>((state) => state.speed);
    final changed = speed != 1;
    final duration = WkdMotion.of(context, WkdMotion.short);
    return Tooltip(
      message: locales.playerSpeed,
      child: Semantics(
        button: true,
        selected: changed,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: PlayerService.getInstance().speedUp,
            child: SizedBox(
              height: WkdSpace.s12,
              child: Center(
                child: AnimatedContainer(
                  duration: duration,
                  curve: WkdMotion.change,
                  height: WkdSpace.s8,
                  padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: changed
                        ? colors.secondaryContainer
                        : colors.secondaryContainer.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(WkdShape.full),
                  ),
                  child: AnimatedSize(
                    duration: duration,
                    curve: WkdMotion.change,
                    child: Text(
                      '${NumberFormat('0.##', locales.localeName).format(speed)}x',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: changed
                            ? colors.onSecondaryContainer
                            : colors.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

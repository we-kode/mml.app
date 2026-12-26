import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/play_pause_icon.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:provider/provider.dart';

/// Button that pauses or resumes the playback of the current record. A
/// livestream can also be paused while it connects or waits.
class PlayerPlayButton extends StatelessWidget {
  /// Whether the button is the prominent filled main action of the full
  /// player instead of a standard icon button.
  final bool large;

  /// Color of the icon of the small button, the theme's if not set.
  final Color? color;

  /// Initializes the button.
  const PlayerPlayButton({super.key, this.large = false, this.color});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final state = context.watch<PlayerState>();
    final onPressed = state.isLoading && state.currentRecord is! Livestream
        ? null
        : () => state.isPlaying
              ? PlayerService.getInstance().pause()
              : PlayerService.getInstance().resume();
    // play turns into pause and back
    final icon = PlayPauseIcon(playing: state.isPlaying);
    final tooltip = state.isPlaying ? locales.playerPause : locales.playerPlay;
    final colors = Theme.of(context).colorScheme;
    return large
        ? IconButton.filled(
            iconSize: WkdSpace.s8 + WkdSpace.s1,
            padding: const EdgeInsets.all(WkdSpace.s4),
            style: IconButton.styleFrom(
              // the tonal colors of the main actions of the app, e.g. playing
              // a playlist
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
              // a rounded square, which morphs further when pressed
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(WkdShape.extraLarge),
              ),
            ),
            tooltip: tooltip,
            onPressed: onPressed,
            icon: icon,
          )
        : IconButton(
            color: color,
            tooltip: tooltip,
            onPressed: onPressed,
            icon: icon,
          );
  }
}

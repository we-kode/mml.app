import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_play_button.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:provider/provider.dart';

/// Controls of the full player for a record: shuffle, previous, back 10
/// seconds, play, forward 10 seconds, next and repeat. The row shrinks to the
/// available width.
class PlayerControls extends StatelessWidget {
  /// Initializes the controls.
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final state = context.watch<PlayerState>();
    final player = PlayerService.getInstance();
    final loading = state.isLoading;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.shuffle,
            isSelected: state.shuffle,
            onPressed: () => player.shuffle = !state.shuffle,
            icon: const Icon(Symbols.shuffle_rounded),
            selectedIcon: const Icon(Symbols.shuffle_on_rounded),
          ),
          IconButton(
            iconSize: WkdSpace.s8 + WkdSpace.s1,
            tooltip: locales.playerPrevious,
            onPressed: state.shuffle || loading ? null : player.playPrevious,
            icon: const Icon(Symbols.skip_previous_rounded, fill: 1),
          ),
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerRewind,
            onPressed: loading ? null : player.rewind,
            icon: const Icon(Symbols.replay_10_rounded),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: WkdSpace.s2),
            child: PlayerPlayButton(large: true),
          ),
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerForward,
            onPressed: loading ? null : player.fastForward,
            icon: const Icon(Symbols.forward_10_rounded),
          ),
          IconButton(
            iconSize: WkdSpace.s8 + WkdSpace.s1,
            tooltip: locales.playerNext,
            onPressed: loading ? null : player.playNext,
            icon: const Icon(Symbols.skip_next_rounded, fill: 1),
          ),
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.repeat,
            isSelected: state.repeat != PlayerRepeatMode.none,
            onPressed: state.shuffle
                ? null
                : () => player.repeat =
                      PlayerRepeatMode.values[(state.repeat.index + 1) %
                          PlayerRepeatMode.values.length],
            icon: Icon(switch (state.repeat) {
              PlayerRepeatMode.all => Symbols.repeat_on_rounded,
              PlayerRepeatMode.one => Symbols.repeat_one_on_rounded,
              PlayerRepeatMode.none => Symbols.repeat_rounded,
            }),
          ),
        ],
      ),
    );
  }
}

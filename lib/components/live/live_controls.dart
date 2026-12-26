import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_play_button.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:provider/provider.dart';

/// Controls of the full player for a livestream: why nothing is received,
/// while it waits or cannot be reached in this network, and the play button.
class LiveControls extends StatelessWidget {
  /// Initializes the controls.
  const LiveControls({super.key});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final state = context.watch<PlayerState>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.isWaiting)
          Text(locales.livestreamWaiting, style: theme.textTheme.bodyMedium),
        if (state.isUnreachable) _unreachable(context),
        const SizedBox(height: WkdSpace.s2),
        // at the place of the play button of a record; the playback ends
        // with the button at the top like for records
        const PlayerPlayButton(large: true),
      ],
    );
  }

  // explains, that the network and not the app keeps the livestream away
  Widget _unreachable(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              locales.livestreamUnreachable,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            tooltip: locales.livestreamUnreachableWhy,
            icon: const Icon(Symbols.info),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(locales.livestreamUnreachable),
                content: Text(locales.livestreamUnreachableHint),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(locales.close),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

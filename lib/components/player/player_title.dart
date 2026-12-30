import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_favorite_button.dart';
import 'package:mml_app/components/player/player_speed_button.dart';
import 'package:mml_app/components/player/player_text_hero.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/records/record_actions.dart';

/// Title and artist of the played record in the full player with its speed.
/// Sharing and saving belong to the record, so they sit next to its title.
class PlayerTitle extends StatelessWidget {
  /// The played record.
  final Record? record;

  /// Initializes the title.
  const PlayerTitle({super.key, required this.record});

  /// Tag of the title flying between the mini player and the player.
  static const Object titleTag = 'playerTitle';

  /// Tag of the artist flying between the mini player and the player.
  static const Object artistTag = 'playerArtist';

  @override
  Widget build(BuildContext context) {
    final record = this.record;
    final actions = RecordActionsViewModel();
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = record?.title ?? locales.unknown;
    final subtitle = record is Livestream
        ? null
        : record?.artist ?? locales.unknown;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: WkdSpace.s6,
        end: WkdSpace.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: title,
                  triggerMode: TooltipTriggerMode.longPress,
                  child: PlayerTextHero(
                    tag: titleTag,
                    text: title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (subtitle != null)
                  PlayerTextHero(
                    tag: artistTag,
                    text: subtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (record != null && record is! Livestream)
            const PlayerSpeedButton(),
          if (record != null &&
              record is! LocalRecord &&
              record is! Livestream) ...[
            ValueListenableBuilder<bool>(
              valueListenable: actions.supportsSharing,
              builder: (context, supported, _) => supported
                  ? IconButton(
                      tooltip: locales.sharePlayLink,
                      onPressed: () => actions.sharePlayLink(context),
                      icon: const Icon(Symbols.link),
                    )
                  : const SizedBox.shrink(),
            ),
            PlayerFavoriteButton(record: record),
          ],
        ],
      ),
    );
  }
}

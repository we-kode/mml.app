import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_area_tab.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/player/player_area.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Tabs below the head of the full player. The chosen one shows its area
/// instead of the cover, a second tap shows the cover again.
class PlayerAreaTabs extends StatelessWidget {
  /// Areas offered for the record.
  final List<PlayerArea> areas;

  /// The shown area.
  final PlayerArea selected;

  /// Whether shuffle is on, so the records played next are not known.
  final bool shuffle;

  /// Called with the area to be shown.
  final ValueChanged<PlayerArea> onChanged;

  /// Initializes the tabs.
  const PlayerAreaTabs({
    super.key,
    required this.areas,
    required this.selected,
    required this.shuffle,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final tabs = {
      PlayerArea.upNext: (Symbols.queue_music_rounded, locales.playerUpNext),
      PlayerArea.transcript: (Symbols.lyrics_rounded, locales.playerTranscript),
      PlayerArea.similar: (
        Symbols.library_music_rounded,
        locales.playerSimilar,
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      // as wide as their labels, centered, not stretched over the width
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: WkdSpace.s2,
        children: [
          for (final MapEntry(key: area, value: (icon, label)) in tabs.entries)
            if (areas.contains(area))
              Flexible(
                child: PlayerAreaTab(
                  icon: icon,
                  label: label,
                  selected: area == selected,
                  disabled: area == PlayerArea.upNext && shuffle,
                  onTap: () =>
                      onChanged(area == selected ? PlayerArea.cover : area),
                ),
              ),
        ],
      ),
    );
  }
}

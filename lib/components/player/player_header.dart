import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_badge.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Head of the full player: minimizing at the left, ending the playback at the
/// right, the same for records and livestreams.
class PlayerHeader extends StatelessWidget {
  /// The played record.
  final Record? record;

  /// Returns to the mini player.
  final VoidCallback onMinimize;

  /// Ends the playback.
  final VoidCallback onClose;

  /// Initializes the head.
  const PlayerHeader({
    super.key,
    required this.record,
    required this.onMinimize,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final record = this.record;
    final locales = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      child: Row(
        children: [
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerMinimize,
            onPressed: onMinimize,
            icon: const Icon(Symbols.keyboard_arrow_down_rounded),
          ),
          const Spacer(),
          if (record is Livestream) ...[
            LiveBadge(live: record.state.isLive),
            const Spacer(),
          ],
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerStop,
            onPressed: onClose,
            icon: const Icon(Symbols.close_rounded),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_media.dart';
import 'package:mml_app/components/player/cover_accent_theme.dart';
import 'package:mml_app/components/player/player_cover.dart';
import 'package:mml_app/components/player/record_queue_carousel.dart';
import 'package:mml_app/components/player/transcript_view.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/player/player_area.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/player/player.dart';
import 'package:mml_app/view_models/records/record_actions.dart';

/// Chosen area of the full player: the cover, the records played next, the text
/// or similar records. A livestream shows its picture or loudness.
class PlayerAreaView extends StatelessWidget {
  /// The played record.
  final Record? record;

  /// The shown area.
  final PlayerArea area;

  /// Repeat mode, which changes the records played next.
  final PlayerRepeatMode repeat;

  /// Initializes the area.
  const PlayerAreaView({
    super.key,
    required this.record,
    required this.area,
    required this.repeat,
  });

  /// Number of records shown as played next.
  static const int _upcoming = 20;

  @override
  Widget build(BuildContext context) {
    final record = this.record;
    final player = PlayerViewModel();
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (record is Livestream) {
      return LiveMedia(livestream: record);
    }

    final content = switch (area) {
      PlayerArea.upNext => RecordQueueCarousel(
        key: const ValueKey(PlayerArea.upNext),
        reloadKey: (record?.recordId, repeat),
        load: () => player.upcoming(_upcoming),
        empty: locales.playerNoUpcoming,
        onTap: player.playUpcoming,
      ),
      PlayerArea.similar => RecordQueueCarousel(
        key: const ValueKey(PlayerArea.similar),
        reloadKey: record?.recordId,
        load: () => RecordActionsViewModel().similar(record!.recordId!),
        empty: locales.noSimilarRecords,
        onTap: player.play,
      ),
      PlayerArea.transcript => DecoratedBox(
        key: const ValueKey(PlayerArea.transcript),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(WkdShape.large),
        ),
        child: TranscriptView(
          record: record!,
          showTitle: false,
          padding: const EdgeInsets.all(WkdSpace.s4),
        ),
      ),
      PlayerArea.cover => CoverAccentTheme(
        key: const ValueKey(PlayerArea.cover),
        record: record,
        child: PlayerCover(record: record),
      ),
    };
    // the areas fade through each other and the new one grows slightly
    return AnimatedSwitcher(
      duration: WkdMotion.of(context, WkdMotion.medium),
      switchInCurve: const Interval(0.3, 1, curve: WkdMotion.enter),
      switchOutCurve: const Interval(0.6, 1, curve: WkdMotion.exit),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: content,
    );
  }
}

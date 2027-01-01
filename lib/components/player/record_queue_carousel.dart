import 'dart:math';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Carousel of records in the area of the cover of the player, e.g. the
/// records played next or similar records, each as card of its cover with
/// title and artist. Shows the [empty] text, if there are none.
class RecordQueueCarousel extends StatelessWidget {
  /// Loads the records.
  final Future<List<Record>> Function() load;

  /// Loads the records again, when it changes.
  final Object? reloadKey;

  /// Text shown, if there are no records.
  final String empty;

  /// Called with the tapped record.
  final ValueChanged<Record> onTap;

  /// Initializes the carousel.
  const RecordQueueCarousel({
    super.key,
    required this.load,
    required this.empty,
    required this.onTap,
    this.reloadKey,
  });

  @override
  Widget build(BuildContext context) {
    return AsyncContent<List<Record>>(
      key: ValueKey(reloadKey),
      load: load,
      builder: (context, records) => records.isEmpty
          ? _empty(context)
          : LayoutBuilder(
              // the largest card is about as high as wide
              builder: (context, constraints) => Center(
                child: SizedBox(
                  height: min(
                    constraints.maxHeight,
                    constraints.maxWidth * 0.6,
                  ),
                  child: CarouselView.weighted(
                    flexWeights: const [3, 2, 1],
                    itemSnapping: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(WkdShape.large),
                    ),
                    onTap: (index) => onTap(records[index]),
                    children: [
                      for (final record in records) _card(context, record),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _empty(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.queue_music,
              size: WkdSpace.s12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: WkdSpace.s2),
            Text(
              empty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  // the cover with title and artist on a fading surface at its bottom
  Widget _card(BuildContext context, Record record) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: colors.surfaceContainerHighest,
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child:
                record.getCover() ??
                Icon(Symbols.music_note, color: colors.onSurfaceVariant),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  colors.surfaceContainerHighest.withValues(alpha: 0.95),
                  colors.surfaceContainerHighest.withValues(alpha: 0),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                WkdSpace.s3,
                WkdSpace.s6,
                WkdSpace.s3,
                WkdSpace.s3,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    record.title ?? record.getDisplayDescription(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (record.artist != null)
                    Text(
                      record.artist!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

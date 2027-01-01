import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_shape.dart';

/// Square of the covers of up to four [records], e.g. of a playlist: one
/// cover fills the square, two share it side by side, three show one large
/// cover with two small ones, four fill its quarters. Without covers the
/// [icon] is shown.
class CoverMosaic extends StatelessWidget {
  /// Records whose covers are shown.
  final List<Record> records;

  /// Icon shown, when no record has a cover.
  final IconData icon;

  /// Initializes the mosaic.
  const CoverMosaic({
    super.key,
    required this.records,
    this.icon = Symbols.folder_special,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // records of the same album share their cover, which is shown once
    final seen = <String>{};
    final covers = [
      for (final record in records)
        if (seen.add(record.getAvatarString() ?? '')) ?record.getCover(),
    ].take(4).toList();
    Widget tile(Widget child) =>
        FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: child);
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WkdShape.medium),
        child: ColoredBox(
          color: theme.colorScheme.surfaceContainerHighest,
          child: switch (covers) {
            [] => tile(Icon(icon, color: theme.colorScheme.onSurfaceVariant)),
            [final one] => tile(one),
            [final left, final right] => Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(left)),
                Expanded(child: tile(right)),
              ],
            ),
            [final large, final top, final bottom] => Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(large)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: tile(top)),
                      Expanded(child: tile(bottom)),
                    ],
                  ),
                ),
              ],
            ),
            _ => GridView.count(
              crossAxisCount: 2,
              physics: const NeverScrollableScrollPhysics(),
              children: [for (final cover in covers) tile(cover)],
            ),
          },
        ),
      ),
    );
  }
}

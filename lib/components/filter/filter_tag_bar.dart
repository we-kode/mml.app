import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Horizontally scrolling bar of the filter [tags] of a list, which starts
/// with the [leading] widgets and the button to remove all filters.
class FilterTagBar extends StatelessWidget {
  /// Widgets in front of the filters, like the number of the shown items.
  final List<Widget> leading;

  /// The filter tags.
  final List<Widget> tags;

  /// Removes all filters; the button is hidden while it is `null`.
  final VoidCallback? onClear;

  /// Initializes the bar.
  const FilterTagBar({
    super.key,
    required this.tags,
    this.leading = const [],
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: WkdSpace.s2,
          children: [
            ...leading,
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                icon: const Icon(Symbols.filter_list_off),
                tooltip: AppLocalizations.of(context)!.removeAllFilters,
              ),
            ...tags,
          ],
        ),
      ),
    );
  }
}

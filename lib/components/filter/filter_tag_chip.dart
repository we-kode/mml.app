import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Filter tag of a list, which changes its filter on press and shows the
/// chosen [value] while the filter is [active].
class FilterTagChip extends StatelessWidget {
  /// Name of the filter.
  final String label;

  /// Icon of the filter.
  final IconData icon;

  /// Whether the filter is set.
  final bool active;

  /// Whether the active filter excludes its values.
  final bool excluded;

  /// Chosen value of the active filter, shown after the [label].
  final String? value;

  /// Called on press to change the filter.
  final VoidCallback onPressed;

  /// Called to remove the active filter.
  final VoidCallback onCleared;

  /// Initializes the chip.
  const FilterTagChip({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.onPressed,
    required this.onCleared,
    this.excluded = false,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    var activeColor = colors.onSecondaryContainer;
    var name = active && excluded
        ? AppLocalizations.of(context)!.excludedTag(label)
        : label;
    return InputChip(
      selected: active,
      side: active ? BorderSide.none : null,
      label: Text(value == null ? name : '$name: $value'),
      labelStyle: active ? TextStyle(color: activeColor) : null,
      avatar: Icon(icon, color: active ? activeColor : colors.onSurfaceVariant),
      deleteIconColor: active ? activeColor : null,
      onPressed: onPressed,
      onDeleted: active ? onCleared : null,
    );
  }
}

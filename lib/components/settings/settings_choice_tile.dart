import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/settings/settings_style.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Row of the settings with a dropdown at its end.
class SettingsChoiceTile<T> extends StatelessWidget {
  /// Icon of the setting.
  final IconData icon;

  /// Name of the setting.
  final String title;

  /// The chosen value.
  final T selected;

  /// The values to choose from with their labels.
  final List<(T, String)> options;

  /// Called with the chosen value.
  final ValueChanged<T> onSelected;

  /// Widget before the chosen value in the dropdown.
  final Widget? leading;

  /// Explanation below the row, as the dropdown leaves too little width for it
  /// next to it.
  final String? hint;

  /// Initializes the row.
  const SettingsChoiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
    this.leading,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tile = ListTile(
      minTileHeight: SettingsStyle.controlRowHeight,
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownMenu<T>(
        // the labels follow the language of the app
        key: ValueKey(Localizations.localeOf(context).toString()),
        width: SettingsStyle.dropdownWidth,
        inputDecorationTheme: SettingsStyle.dropdownDecoration(theme),
        selectOnly: true,
        leadingIcon: leading,
        dropdownMenuEntries: [
          for (final (value, label) in options)
            DropdownMenuEntry(value: value, label: label),
        ],
        initialSelection: selected,
        onSelected: (value) => onSelected(value as T),
      ),
    );
    final hint = this.hint;
    if (hint == null) {
      return tile;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tile,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
          child: Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

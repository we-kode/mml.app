import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/components/settings/settings_choice_tile.dart';
import 'package:mml_app/models/settings/settings_entry.dart';

/// Creates a setting, which is switched on and off.
SettingsEntry toggleEntry(
  IconData icon,
  String title,
  bool value,
  ValueChanged<bool>? onChanged, {
  String? hint,
}) => SettingsEntry(
  title,
  subtitle: hint,
  WkdSwitchTile(
    secondary: Icon(icon),
    title: Text(title),
    subtitle: hint == null ? null : Text(hint),
    value: value,
    onChanged: onChanged,
  ),
);

/// Creates a row, which opens or does something.
SettingsEntry actionEntry(
  IconData icon,
  String title,
  VoidCallback onTap, {
  Widget? trailing,
  String? hint,
}) => SettingsEntry(
  title,
  subtitle: hint,
  ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: hint == null ? null : Text(hint),
    trailing: trailing,
    onTap: onTap,
  ),
);

/// Creates a setting, whose value is chosen from the [options] with their
/// labels.
SettingsEntry choiceEntry<T>(
  IconData icon,
  String title,
  T selected,
  List<(T, String)> options,
  ValueChanged<T> onSelected, {
  Widget? leading,
  String? hint,
}) => SettingsEntry(
  title,
  subtitle: hint,
  SettingsChoiceTile<T>(
    icon: icon,
    title: title,
    selected: selected,
    options: options,
    onSelected: onSelected,
    leading: leading,
    hint: hint,
  ),
);

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/settings_dialogs.dart';
import 'package:mml_app/components/settings/settings_button.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Server connection and registration.
List<SettingsEntry> connectionEntries(
  BuildContext context,
  SettingsViewModel vm,
) {
  final locales = vm.locales;
  return [
    actionEntry(
      Symbols.qr_code_2,
      locales.changeServerConnection,
      vm.navigation.openServerConnection,
      trailing: const Icon(Symbols.chevron_right),
    ),
    SettingsEntry(
      locales.removeRegistration,
      SettingsButton(
        icon: Symbols.app_blocking,
        label: locales.removeRegistration,
        onPressed: () => SettingsDialogs.removeRegistration(context, vm),
        danger: true,
      ),
    ),
  ];
}

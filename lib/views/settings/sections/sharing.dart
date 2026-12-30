import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Share links and their options, empty without share links.
List<SettingsEntry> sharingEntries(SettingsViewModel vm) {
  final locales = vm.locales;
  return [
    if (vm.shareOptionsAvailable)
      actionEntry(
        ShareAction.iconData,
        locales.shareSettings,
        vm.navigation.showShareSettings,
        hint: locales.shareSettingsHint,
        trailing: const Icon(Symbols.chevron_right),
      ),
    if (vm.shareLinksAvailable)
      actionEntry(
        Symbols.link,
        locales.shareMyLinks,
        vm.navigation.showShareLinks,
        hint: locales.shareMyLinksInfo,
        trailing: const Icon(Symbols.chevron_right),
      ),
  ];
}

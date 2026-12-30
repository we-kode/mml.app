import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Help, legal information, licenses and version.
List<SettingsEntry> infoEntries(SettingsViewModel vm) {
  final locales = vm.locales;
  return [
    actionEntry(
      Symbols.help,
      locales.faq,
      vm.navigation.showFAQ,
      trailing: const Icon(Symbols.chevron_right),
    ),
    if (AppConfig.supportEMail.isNotEmpty)
      actionEntry(
        Symbols.feedback,
        locales.sendFeedback,
        () => vm.navigation.sendFeedback(locales.appTitle),
      ),
    if (AppConfig.legalInfoUrl.isNotEmpty)
      actionEntry(
        Symbols.privacy_tip,
        locales.legalInformation,
        vm.navigation.showLegalInformation,
        trailing: const Icon(Symbols.open_in_new),
      ),
    actionEntry(
      Symbols.license,
      locales.licenses,
      vm.navigation.showLicensesOverview,
      trailing: const Icon(Symbols.chevron_right),
    ),
    SettingsEntry(
      vm.version,
      ListTile(
        leading: const Icon(Symbols.new_releases),
        title: Text(vm.version),
      ),
    ),
  ];
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/extensions/settings/settings_category.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/components/settings/settings_style.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Online status, backup on the server and the data saved about the device.
List<SettingsEntry> privacyEntries(SettingsViewModel vm) {
  final locales = vm.locales;
  final settings = vm.privacy;
  return [
    toggleEntry(
      Symbols.wifi_tethering,
      locales.showOnlineStatus,
      settings.showOnlineStatus,
      settings.updateShowOnlineStatus,
      hint: locales.showOnlineStatusHint,
    ),
    toggleEntry(
      Symbols.bar_chart,
      locales.shareStatistics,
      settings.shareStatistics,
      settings.updateShareStatistics,
      hint: locales.shareStatisticsHint,
    ),
    toggleEntry(
      Symbols.bookmark_star,
      locales.favoriteBackup,
      settings.favoriteBackup,
      settings.updateFavoriteBackup,
      hint: locales.favoriteBackupHint,
    ),
    toggleEntry(
      Symbols.settings_backup_restore,
      locales.settingsBackup,
      settings.settingsBackup,
      settings.updateSettingsBackup,
      hint: locales.settingsBackupHint,
    ),
    for (final category in SettingsCategory.values)
      SettingsEntry(
        category.label(locales),
        WkdSwitchTile(
          key: ValueKey(category),
          contentPadding: const EdgeInsetsDirectional.only(
            start: SettingsStyle.nestedIndent,
            end: WkdSpace.s4,
          ),
          title: Text(category.label(locales)),
          value: settings.backupCategories.contains(category),
          onChanged: settings.settingsBackup
              ? (value) => settings.updateBackupCategory(category, value)
              : null,
        ),
      ),
    actionEntry(
      Symbols.database,
      locales.clientData,
      vm.navigation.showClientData,
      hint: locales.clientDataInfo,
      trailing: const Icon(Symbols.chevron_right),
    ),
    if (AppConfig.privacyUrl.isNotEmpty)
      actionEntry(
        Symbols.verified_user,
        locales.privacyPolicy,
        vm.navigation.showPrivacyPolicy,
        trailing: const Icon(Symbols.open_in_new),
      ),
  ];
}

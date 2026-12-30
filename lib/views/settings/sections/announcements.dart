import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/settings_dialogs.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Messages of the server.
List<SettingsEntry> announcementsEntries(
  BuildContext context,
  SettingsViewModel vm,
) {
  final locales = vm.locales;
  return [
    toggleEntry(
      Symbols.campaign,
      locales.showAnnouncementBanner,
      vm.showAnnouncementBanner,
      vm.updateShowAnnouncementBanner,
    ),
    actionEntry(
      Symbols.notifications,
      locales.showAnnouncements,
      () => SettingsDialogs.announcements(context, vm),
    ),
  ];
}

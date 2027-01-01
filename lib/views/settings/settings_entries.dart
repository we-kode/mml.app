import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/types/settings/settings_section.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/sections/announcements.dart';
import 'package:mml_app/views/settings/sections/appearance.dart';
import 'package:mml_app/views/settings/sections/connection.dart';
import 'package:mml_app/views/settings/sections/info.dart';
import 'package:mml_app/views/settings/sections/playback.dart';
import 'package:mml_app/views/settings/sections/privacy.dart';
import 'package:mml_app/views/settings/sections/records.dart';
import 'package:mml_app/views/settings/sections/sharing.dart';
import 'package:mml_app/views/settings/sections/storage.dart';

/// Returns the settings of the [section] with the values of the [vm]. A
/// section without settings, e.g. sharing without share links, is empty.
List<SettingsEntry> settingsEntries(
  BuildContext context,
  SettingsViewModel vm,
  SettingsSection section,
) => switch (section) {
  SettingsSection.appearance => appearanceEntries(context, vm),
  SettingsSection.records => recordsEntries(context, vm),
  SettingsSection.playback => playbackEntries(vm),
  SettingsSection.sharing => sharingEntries(vm),
  SettingsSection.announcements => announcementsEntries(context, vm),
  SettingsSection.privacy => privacyEntries(vm),
  SettingsSection.storage => storageEntries(context, vm),
  SettingsSection.connection => connectionEntries(context, vm),
  SettingsSection.info => infoEntries(vm),
};

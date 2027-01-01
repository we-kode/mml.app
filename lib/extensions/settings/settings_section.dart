import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/types/settings/settings_section.dart';

/// Name, short description and icon of a [SettingsSection].
extension SettingsSectionDisplay on SettingsSection {
  /// Returns the translated name of the section.
  String label(AppLocalizations locales) => switch (this) {
    SettingsSection.appearance => locales.settingsSectionAppearance,
    SettingsSection.records => locales.records,
    SettingsSection.playback => locales.settingsSectionPlayback,
    SettingsSection.sharing => locales.settingsSectionSharing,
    SettingsSection.announcements => locales.announcements,
    SettingsSection.privacy => locales.settingsSectionPrivacy,
    SettingsSection.storage => locales.settingsSectionStorage,
    SettingsSection.connection => locales.settingsSectionConnection,
    SettingsSection.info => locales.settingsSectionInfo,
  };

  /// Returns the translated short description of the section.
  String description(AppLocalizations locales) => switch (this) {
    SettingsSection.appearance => locales.settingsSectionAppearanceHint,
    SettingsSection.records => locales.settingsSectionRecordsHint,
    SettingsSection.playback => locales.settingsSectionPlaybackHint,
    SettingsSection.sharing => locales.settingsSectionSharingHint,
    SettingsSection.announcements => locales.settingsSectionAnnouncementsHint,
    SettingsSection.privacy => locales.settingsSectionPrivacyHint,
    SettingsSection.storage => locales.settingsSectionStorageHint,
    SettingsSection.connection => locales.settingsSectionConnectionHint,
    SettingsSection.info => locales.settingsSectionInfoHint,
  };

  /// Returns the icon of the section.
  IconData get icon => switch (this) {
    SettingsSection.appearance => Symbols.palette,
    SettingsSection.records => Symbols.library_music,
    SettingsSection.playback => Symbols.play_circle,
    SettingsSection.sharing => Symbols.share,
    SettingsSection.announcements => Symbols.campaign,
    SettingsSection.privacy => Symbols.shield_person,
    SettingsSection.storage => Symbols.cached,
    SettingsSection.connection => Symbols.qr_code_2,
    SettingsSection.info => Symbols.info,
  };
}

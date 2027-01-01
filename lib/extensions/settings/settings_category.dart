import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/types/settings/settings_category.dart';

/// Name of a [SettingsCategory] in the settings.
extension SettingsCategoryDisplay on SettingsCategory {
  /// Returns the translated name of the category.
  String label(AppLocalizations locales) => switch (this) {
    SettingsCategory.appearance => locales.settingsCategoryAppearance,
    SettingsCategory.list => locales.settingsCategoryList,
    SettingsCategory.playback => locales.settingsCategoryPlayback,
    SettingsCategory.privacy => locales.settingsCategoryPrivacy,
    SettingsCategory.sharing => locales.settingsCategorySharing,
  };
}

import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/settings/app_language.dart';

/// Name of an [AppLanguage] in the settings.
extension AppLanguageDisplay on AppLanguage {
  /// Returns the name of the language with its flag or the translated name of
  /// the system language.
  String label(AppLocalizations locales) =>
      this == AppLanguage.system ? locales.languageSystem : '$flag $nativeName';
}

import 'package:material_ui/material_ui.dart';

/// Languages the user can choose for the app.
enum AppLanguage {
  /// Language of the operating system.
  system(null, '', ''),

  /// German.
  de(Locale('de'), '🇩🇪', 'Deutsch'),

  /// English.
  en(Locale('en'), '🇬🇧', 'English'),

  /// Russian.
  ru(Locale('ru'), '🇷🇺', 'Русский'),

  /// Ukrainian.
  uk(Locale('uk'), '🇺🇦', 'Українська');

  /// Locale of the language or null to follow the operating system.
  final Locale? locale;

  /// Flag of the country of the language as emoji.
  final String flag;

  /// Name of the language in the language itself.
  final String nativeName;

  const AppLanguage(this.locale, this.flag, this.nativeName);

  /// Locales of all languages the app supports.
  static List<Locale> get supportedLocales =>
      values.map((language) => language.locale).nonNulls.toList();

  /// Returns the language stored under [name] or [system], if it is unknown.
  static AppLanguage parse(String? name) => AppLanguage.values.firstWhere(
    (language) => language.name == name,
    orElse: () => system,
  );
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Icon and name of a [ThemeMode] in the settings.
extension ThemeModeDisplay on ThemeMode {
  /// Icon of the mode.
  IconData get icon => switch (this) {
    ThemeMode.system => Symbols.brightness_auto,
    ThemeMode.light => Symbols.light_mode,
    ThemeMode.dark => Symbols.dark_mode,
  };

  /// Returns the translated name of the mode.
  String label(AppLocalizations locales) => switch (this) {
    ThemeMode.system => locales.themeSystem,
    ThemeMode.light => locales.themeLight,
    ThemeMode.dark => locales.themeDark,
  };
}

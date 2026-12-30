import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/theme/wkd_theme.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that holds the theme mode, the color palette and the language
/// chosen by the user and notifies the app, when they change.
class AppearanceService extends ChangeNotifier {
  /// Instance of the appearance service.
  static final AppearanceService _instance = AppearanceService._();

  /// Instance of the [SecureStorageService] the choices are stored in.
  final SecureStorageService _store = SecureStorageService.getInstance();

  /// Chosen theme mode. Follows the operating system by default.
  ThemeMode themeMode = ThemeMode.system;

  /// Chosen color palette. WeKoDe by default.
  ColorPalette palette = ColorPalette.wekode;

  /// Chosen language. Follows the operating system by default.
  AppLanguage language = AppLanguage.system;

  ColorScheme? _systemLight;
  ColorScheme? _systemDark;

  /// Private constructor of the service.
  AppearanceService._();

  /// Returns the singleton instance of the [AppearanceService].
  static AppearanceService getInstance() {
    return _instance;
  }

  /// Whether the operating system provides colors for the
  /// [ColorPalette.system] palette.
  bool get systemColorsAvailable => _systemLight != null;

  /// Locale of the chosen language or the best match of the system locales
  /// with the supported ones.
  Locale get resolvedLocale =>
      language.locale ??
      basicLocaleListResolution(
        WidgetsBinding.instance.platformDispatcher.locales,
        AppLanguage.supportedLocales,
      );

  /// Loads the stored choices and the colors of the operating system. The
  /// defaults are kept, if the choices can not be read.
  Future<void> init() async {
    try {
      await _loadChoices();
    } catch (_) {
      // The defaults are used, e.g. while the keychain is locked.
    }
    await _loadSystemColors();
  }

  Future<void> _loadChoices() async {
    final mode = await _store.get(StorageKey.themeMode);
    themeMode = ThemeMode.values.firstWhere(
      (value) => value.name == mode,
      orElse: () => ThemeMode.system,
    );
    palette = ColorPalette.parse(await _store.get(StorageKey.colorPalette));
    language = AppLanguage.parse(await _store.get(StorageKey.language));
  }

  Future<void> _loadSystemColors() async {
    try {
      final corePalette = await DynamicColorPlugin.getCorePalette();
      if (corePalette != null) {
        _systemLight = corePalette.toColorScheme();
        _systemDark = corePalette.toColorScheme(brightness: Brightness.dark);
        return;
      }
      final accent = await DynamicColorPlugin.getAccentColor();
      if (accent != null) {
        _systemLight = ColorScheme.fromSeed(seedColor: accent);
        _systemDark = ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        );
      }
    } catch (_) {
      // Platforms without system colors use the WeKoDe colors.
    }
  }

  /// Returns the theme of the chosen palette with the given [brightness].
  ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    var scheme = palette == ColorPalette.system && systemColorsAvailable
        ? (dark ? _systemDark! : _systemLight!)
        : palette.scheme(brightness);
    if (dark) {
      scheme = scheme.copyWith(shadow: Colors.transparent);
    }
    return wkdTheme(scheme, dark ? darkStatusColors : lightStatusColors);
  }

  /// Sets and stores the theme [mode].
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _store.set(StorageKey.themeMode, mode.name);
  }

  /// Sets and stores the color palette [value].
  Future<void> setPalette(ColorPalette value) async {
    palette = value;
    notifyListeners();
    await _store.set(StorageKey.colorPalette, value.name);
  }

  /// Sets and stores the language [value].
  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    notifyListeners();
    await _store.set(StorageKey.language, value.name);
  }
}

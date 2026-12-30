import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/services/settings/appearance.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = AppearanceService.getInstance();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'uses system mode, WeKoDe colors and system language by default',
    () async {
      await service.init();

      expect(service.themeMode, ThemeMode.system);
      expect(service.palette, ColorPalette.wekode);
      expect(service.language, AppLanguage.system);
      expect(service.theme(Brightness.light).colorScheme, lightColorScheme);
      expect(
        service.theme(Brightness.dark).colorScheme,
        darkColorScheme.copyWith(shadow: Colors.transparent),
      );
    },
  );

  test('stores and restores the choices', () async {
    await service.setThemeMode(ThemeMode.dark);
    await service.setPalette(ColorPalette.forest);
    await service.setLanguage(AppLanguage.uk);

    service
      ..themeMode = ThemeMode.system
      ..palette = ColorPalette.wekode
      ..language = AppLanguage.system;
    await service.init();

    expect(service.themeMode, ThemeMode.dark);
    expect(service.palette, ColorPalette.forest);
    expect(service.language, AppLanguage.uk);
    expect(service.resolvedLocale, const Locale('uk'));
  });

  test('falls back to the defaults for unknown stored values', () async {
    FlutterSecureStorage.setMockInitialValues({
      'themeMode': 'sepia',
      'colorPalette': 'unknown',
      'language': 'xx',
    });

    await service.init();

    expect(service.themeMode, ThemeMode.system);
    expect(service.palette, ColorPalette.wekode);
    expect(service.language, AppLanguage.system);
  });

  test(
    'uses the WeKoDe colors for system colors without platform support',
    () async {
      await service.init();
      await service.setPalette(ColorPalette.system);

      expect(service.systemColorsAvailable, isFalse);
      expect(service.theme(Brightness.light).colorScheme, lightColorScheme);
    },
  );

  test('applies the component defaults of the design system', () async {
    await service.init();
    final theme = service.theme(Brightness.light);

    expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
    // dialogs lie on the high surface like in Material 3 and the admin app
    expect(
      theme.dialogTheme.backgroundColor,
      lightColorScheme.surfaceContainerHigh,
    );
    expect(
      theme.searchBarTheme.backgroundColor?.resolve({}),
      lightColorScheme.surfaceContainerHigh,
    );
    expect(theme.cardTheme.color, lightColorScheme.surfaceContainer);
    expect(theme.colorScheme.shadow, lightColorScheme.shadow);
  });

  test('generates the seeded palettes in both brightnesses', () {
    for (final palette in ColorPalette.values.where((p) => p.seed != null)) {
      expect(palette.scheme(Brightness.light).brightness, Brightness.light);
      expect(palette.scheme(Brightness.dark).brightness, Brightness.dark);
    }
  });

  test('offers exactly the languages the app is translated to', () {
    expect(
      AppLanguage.supportedLocales.map((l) => l.languageCode).toSet(),
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
    );
  });
}

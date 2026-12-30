import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/services/settings/local_settings.dart';
import 'package:mml_app/services/client/online_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final appearance = AppearanceService.getInstance();
  final local = LocalSettingsService.getInstance();
  const categories = [SettingsCategory.appearance];

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await appearance.setThemeMode(ThemeMode.system);
    await appearance.setPalette(ColorPalette.wekode);
    await appearance.setLanguage(AppLanguage.system);
  });

  test('collects the appearance', () async {
    await appearance.setThemeMode(ThemeMode.dark);

    expect(await local.collect(categories), {
      'appearance': {
        'themeMode': 'dark',
        'palette': ColorPalette.wekode.name,
        'language': AppLanguage.system.name,
      },
    });
  });

  test('applies a received appearance', () async {
    final language = AppLanguage.values.last;

    await local.apply({
      'appearance': {
        'themeMode': 'light',
        'palette': ColorPalette.values.last.name,
        'language': language.name,
      },
    }, categories);

    expect(appearance.themeMode, ThemeMode.light);
    expect(appearance.palette, ColorPalette.values.last);
    expect(appearance.language, language);
  });

  test('keeps the online status chosen on this device', () async {
    await OnlineStatusService.getInstance().setEnabled(false);

    await local.apply(
      {
        'privacy': {'showOnlineStatus': true},
      },
      const [SettingsCategory.privacy],
    );

    expect(await OnlineStatusService.getInstance().isEnabled(), isFalse);
  });

  test('keeps the settings for invalid or not chosen values', () async {
    await local.apply({
      'appearance': {'themeMode': 'neon', 'palette': 3},
    }, categories);
    await local.apply({
      'appearance': {'themeMode': 'dark'},
    }, const []);
    await local.apply({'appearance': 'dark'}, categories);

    expect(appearance.themeMode, ThemeMode.system);
    expect(appearance.palette, ColorPalette.wekode);
  });
}

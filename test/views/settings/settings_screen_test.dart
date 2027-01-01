import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:mml_app/theme/wkd_theme.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/views/settings/settings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  final locales = lookupAppLocalizations(const Locale('en'));
  late List<String> updates;

  // lets the services answer, which do not use the time of the test
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<FilterAppBar> show(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1500);
    addTearDown(tester.view.reset);
    updates = [];
    databaseFactory = databaseFactorySqflitePlugin;
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.clientName.key: 'Anna Test',
    });
    PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'de.test',
      version: '1.2',
      buildNumber: '3',
      buildSignature: '',
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.tekartik.sqflite'),
      (call) async {
        if (call.method == 'update') {
          updates.add(
            '${call.arguments['sql']} ${call.arguments['arguments']}',
          );
        }
        return switch (call.method) {
          'getDatabasesPath' => '.',
          'openDatabase' => {'id': 1},
          'query' when '${call.arguments['sql']}'.contains('user_version') => [
            {'user_version': 6},
          ],
          // the row of the details of the records and of the favorites
          'query' => [
            {
              'genre': 1,
              'album': 1,
              'language': 0,
              'tracknumber': 1,
              'cover': 1,
              'enabled': 1,
              'confirmedEnabled': 1,
              'changedAt': 0,
              'uploadPending': 0,
              'transferRevision': 0,
            },
          ],
          'insert' || 'update' => 1,
          _ => null,
        };
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.',
    );
    await tester.runAsync(() => DBService.getInstance().database);
    await tester.runAsync(ImageCacheManager.init);

    final bar = FilterAppBar(title: 'settings', enableFilter: true);
    await tester.pumpWidget(
      MaterialApp(
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: SettingsScreen(appBar: bar)),
      ),
    );
    await settle(tester);
    return bar;
  }

  // the backup of the settings and the consent wait before they are sent
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 5));
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  testWidgets('a changed setting is saved on the device', (tester) async {
    await show(tester);
    expect(find.text('Anna Test'), findsOneWidget);
    const storage = FlutterSecureStorage();

    await tap(tester, locales.settingsSectionPlayback);
    await tap(tester, locales.plainSeekBar);
    expect(await storage.read(key: StorageKey.plainSeekBar.key), 'true');

    await tap(tester, locales.records);
    await tap(tester, locales.showGenre);
    expect(updates.single, contains('genre'));
    await tap(tester, locales.saveFilters);
    expect(await storage.read(key: StorageKey.saveFilters.key), 'true');

    await close(tester);
  });

  testWidgets('the categories of the backup need the backup', (tester) async {
    await show(tester);
    await tap(tester, locales.settingsSectionPrivacy);
    int enabled() => tester
        .widgetList<Switch>(find.byType(Switch))
        .where((s) => s.onChanged != null)
        .length;
    final before = enabled();

    await tap(tester, locales.settingsBackup);
    expect(enabled(), lessThan(before));

    await close(tester);
  });

  testWidgets('the search finds the settings of all sections', (tester) async {
    final bar = await show(tester);

    bar.filter.textFilter = locales.plainSeekBar;
    await settle(tester);
    expect(find.text(locales.plainSeekBar), findsOneWidget);

    bar.filter.textFilter = 'nothing like this';
    await settle(tester);
    expect(find.text(locales.settingsNoResults), findsOneWidget);

    await close(tester);
  });
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:mml_app/theme/wkd_theme.dart';
import 'package:mml_app/view_models/playlists/states.dart';
import 'package:mml_app/views/playlists/edit.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  const channel = MethodChannel('com.tekartik.sqflite');
  late AppLocalizations locales;
  EditState? result;
  // whether the database rejects a name, which exists already
  var nameExists = false;

  setUpAll(() async {
    databaseFactory = databaseFactorySqflitePlugin;
    // the font of the tests is wider than the one of the devices
    final fonts =
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium']) {
      roboto.addFont(
        File('$fonts/Roboto-$weight.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await roboto.load();
  });

  setUp(() {
    result = null;
    nameExists = false;
  });

  Future<void> open(WidgetTester tester, String language, int? id) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    // a database with one list
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => switch (call.method) {
        'getDatabasesPath' => '.',
        'openDatabase' => {'id': 1},
        'query' when '${call.arguments['sql']}'.contains('user_version') => [
          {'user_version': 6},
        ],
        'query' => [
          {'id': 1, 'name': 'test'},
        ],
        'update' when nameExists => throw PlatformException(
          code: 'sqlite_error',
          message: 'UNIQUE constraint failed: Playlists.name',
        ),
        'update' => 1,
        _ => null,
      },
    );
    await tester.runAsync(() => DBService.getInstance().database);
    locales = lookupAppLocalizations(Locale(language));
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog<EditState>(
              context: context,
              builder: (_) => PlaylistEditDialog(playlistId: id),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  for (final language in ['de', 'en', 'ru', 'uk']) {
    testWidgets('shows the buttons next to each other in $language', (
      tester,
    ) async {
      await open(tester, language, 1);

      expect(find.text('test'), findsOneWidget);
      expect(
        tester.getCenter(find.text(locales.cancel)).dy,
        tester.getCenter(find.text(locales.save)).dy,
      );
    });
  }

  testWidgets('deletes the list only after a confirmation', (tester) async {
    await open(tester, 'de', 1);

    await tester.tap(find.byTooltip(locales.remove));
    await tester.pumpAndSettle();
    expect(find.text(locales.playlistDeleteConfirmation), findsOneWidget);
    await tester.tap(find.text(locales.cancel).last);
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistEditDialog), findsOneWidget);
    expect(result, isNull);

    await tester.tap(find.byTooltip(locales.remove));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, locales.remove));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistEditDialog), findsNothing);
    expect(result, EditState.delete);
  });

  testWidgets('a new list cannot be deleted', (tester) async {
    await open(tester, 'de', null);

    expect(find.text(locales.addPlaylist), findsOneWidget);
    expect(find.byTooltip(locales.remove), findsNothing);
  });

  testWidgets('closes after saving, but not with a name used already', (
    tester,
  ) async {
    nameExists = true;
    await open(tester, 'de', 1);
    await tester.enterText(find.byType(TextFormField), 'other');
    await tester.tap(find.text(locales.save));
    await tester.pumpAndSettle();
    expect(find.text(locales.playlistUniqueConstraintFailed), findsOneWidget);
    expect(result, isNull);

    nameExists = false;
    await tester.enterText(find.byType(TextFormField), 'another');
    await tester.tap(find.text(locales.save));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistEditDialog), findsNothing);
    expect(result, EditState.save);
  });
}

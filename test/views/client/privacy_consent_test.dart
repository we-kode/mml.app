import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/privacy_choices.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:mml_app/views/client/privacy_consent.dart';

void main() {
  late List<PrivacyChoices> answers;
  late int opened;

  Future<void> show(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    FlutterSecureStorage.setMockInitialValues({});
    answers = [];
    opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: PrivacyConsentScreen(
          createViewModel: () => PrivacyConsentViewModel(
            answer: (choices) async => answers.add(choices),
            open: () async => opened++,
          ),
        ),
      ),
    );
  }

  testWidgets('agreeing shares everything and opens the app', (tester) async {
    await show(tester);

    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();

    expect(answers.single.toJson().values, everyElement(isTrue));
    expect(opened, 1);
  });

  testWidgets('customizing starts with all options off', (tester) async {
    await show(tester);
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();

    final switches = tester.widgetList<WkdSwitchTile>(
      find.byType(WkdSwitchTile, skipOffstage: false),
    );
    expect(switches.map((s) => s.value), [false, false, false, false]);

    await tester.tap(find.text('Share online status'));
    await tester.pumpAndSettle();
    expect(answers, isEmpty);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(answers.single.toJson(), {
      'onlineStatus': true,
      'favoriteBackup': false,
      'settingsBackup': false,
      'statistics': false,
    });
    expect(opened, 1);
  });

  testWidgets('both buttons are in one row', (tester) async {
    await show(tester);

    expect(
      tester.getCenter(find.text('Customize')).dy,
      tester.getCenter(find.text('Agree')).dy,
    );
  });

  testWidgets('back returns to the overview without an answer', (tester) async {
    await show(tester);
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Agree'), findsOneWidget);
    expect(answers, isEmpty);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits small screens with large text in $locale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await show(tester, locale: locale, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsOneWidget);
    });
  }
}

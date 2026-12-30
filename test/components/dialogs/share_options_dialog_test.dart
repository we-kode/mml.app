import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/share_options_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share/share_options.dart';

void main() {
  Future<(ShareOptions, bool)? Function()> open(
    WidgetTester tester,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    (ShareOptions, bool)? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog(
              context: context,
              builder: (_) => ShareOptionsDialog(options: ShareOptions()),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  testWidgets('fills the screen of a phone like the filters', (tester) async {
    final result = await open(tester, const Size(400, 800));

    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Share'));
    await tester.pumpAndSettle();

    expect(result()?.$2, isFalse);
  });

  testWidgets('is a dialog on larger screens', (tester) async {
    await open(tester, const Size(1000, 800));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Share'), findsOneWidget);
  });
}

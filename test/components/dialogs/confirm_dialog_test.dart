import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

void main() {
  Future<Future<bool>> open(WidgetTester tester) async {
    late Future<bool> result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => result = showConfirmDialog(
              context,
              title: 'Download?',
              message: 'Two favorites were transferred.',
              action: 'Now',
              cancel: 'Later',
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('is confirmed with the named action', (tester) async {
    final result = await open(tester);

    expect(find.text('Two favorites were transferred.'), findsOneWidget);
    await tester.tap(find.text('Now'));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  testWidgets('is cancelled with the named cancel action', (tester) async {
    final result = await open(tester);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();

    expect(await result, isFalse);
  });
}

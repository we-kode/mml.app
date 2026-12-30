import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/client_approval.dart';
import 'package:mml_app/view_models/client/approval.dart';
import 'package:mml_app/views/client/approval.dart';

void main() {
  var removed = 0;

  Future<void> show(
    WidgetTester tester, {
    String? code,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    removed = 0;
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
        home: ApprovalScreen(
          createViewModel: () => ApprovalViewModel(
            load: () async => ClientApproval(
              isRegistered: true,
              isApproved: false,
              code: code,
            ),
            open: () async {},
            remove: ({automatic = false}) async => removed++,
            showRejected: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows no code, if none is used', (tester) async {
    await show(tester);
    expect(find.text('Your code'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows the code', (tester) async {
    await show(tester, code: '0427');
    expect(find.text('Your code'), findsOne);
    expect(find.text('0 4 2 7'), findsOne);
  });

  testWidgets('cancelling removes the registration after a question', (
    tester,
  ) async {
    await show(tester);

    await tester.tap(find.text('Cancel registration'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Keep waiting'));
    await tester.pump(const Duration(seconds: 1));
    expect(removed, 0);

    await tester.tap(find.text('Cancel registration'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel registration'));
    await tester.pump(const Duration(seconds: 1));
    expect(removed, 1);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small screen with large text in $locale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await show(tester, code: '0427', locale: locale, textScale: 2);

      expect(tester.takeException(), isNull);
    });
  }
}

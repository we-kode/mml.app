import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/privacy_policy_link.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget link) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: link),
    ),
  );

  testWidgets('is hidden without a privacy policy', (tester) async {
    await show(tester, const PrivacyPolicyLink(url: ''));

    expect(find.text('Privacy Policy'), findsNothing);
  });

  testWidgets('is shown with a privacy policy', (tester) async {
    await show(tester, const PrivacyPolicyLink(url: 'https://a.test/privacy'));

    expect(find.text('Privacy Policy'), findsOneWidget);
  });
}

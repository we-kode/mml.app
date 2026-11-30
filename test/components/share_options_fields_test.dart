import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/share_options_fields.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share_options.dart';

void main() {
  testWidgets('listening is preselected and can be disabled', (tester) async {
    final options = ShareOptions();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: ShareOptionsFields(options: options)),
      ),
    );

    final listening = find.widgetWithText(
      SwitchListTile,
      'Allow listening in the browser',
    );
    expect(tester.widget<SwitchListTile>(listening).value, isTrue);

    await tester.tap(listening);
    await tester.pump();

    expect(options.allowListening, isFalse);
    expect(options.singleUse, isTrue);
    expect(tester.widget<SwitchListTile>(listening).value, isFalse);
  });
}

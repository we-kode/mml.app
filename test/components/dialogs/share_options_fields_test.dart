import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/share_options_fields.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share/share_options.dart';

void main() {
  testWidgets('reports every change of the options at once', (tester) async {
    final options = ShareOptions();
    final changes = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ShareOptionsFields(
            options: options,
            onChanged: (changed) => changes.add(changed.singleUse),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(options.singleUse, isFalse);
    expect(changes, [false]);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/hidden_groups_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client_group.dart';

void main() {
  const groups = [
    ClientGroup(id: 'a', name: 'Choir'),
    ClientGroup(id: 'b', name: 'Youth'),
  ];

  Future<List<String>? Function()> open(WidgetTester tester) async {
    List<String>? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog<List<String>>(
              context: context,
              builder: (_) =>
                  const HiddenGroupsDialog(groups: groups, hidden: ['b']),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    return () => result;
  }

  testWidgets('returns the hidden groups', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Youth'));
    await tester.tap(find.text('Choir'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result(), ['a']);
  });

  testWidgets('keeps at least one group visible', (tester) async {
    await open(tester);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choir'));
    await tester.pump();

    expect(find.text('At least one group must stay visible.'), findsOneWidget);
    final save = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Apply'),
    );
    expect(save.onPressed, isNull);
  });
}

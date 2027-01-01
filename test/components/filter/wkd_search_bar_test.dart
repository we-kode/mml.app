import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/filter/wkd_search_bar.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

void main() {
  Future<void> show(WidgetTester tester, String? text, List<String> changes) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: WkdSearchBar(text: text, onChanged: changes.add),
          ),
        ),
      );

  testWidgets('follows a search set by others', (tester) async {
    final changes = <String>[];
    await show(tester, null, changes);

    await show(tester, 'search', changes);
    expect(find.text('search'), findsOneWidget);

    await show(tester, '', changes);
    expect(find.text('search'), findsNothing);
    expect(changes, isEmpty);
  });

  testWidgets('clears the search with the button', (tester) async {
    final changes = <String>[];
    await show(tester, null, changes);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(changes, ['abc', '']);
    expect(find.text('abc'), findsNothing);
  });
}

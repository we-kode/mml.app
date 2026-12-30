import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/views/settings/hidden_groups.dart';

void main() {
  const groups = [
    ClientGroup(id: 'a', name: 'Choir'),
    ClientGroup(id: 'b', name: 'Youth'),
    ClientGroup(id: 'c', name: 'Seniors'),
  ];

  Future<List<List<String>>> show(
    WidgetTester tester, {
    List<String> hidden = const ['b'],
    Filter? filter,
  }) async {
    final changes = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: HiddenGroupsScreen(
            groups: groups,
            hidden: hidden,
            onChanged: changes.add,
            filter: filter,
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('a switch changes the hidden groups at once', (tester) async {
    final changes = await show(tester);

    await tester.tap(find.text('Youth'));
    await tester.pump();
    await tester.tap(find.text('Choir'));
    await tester.pump();

    expect(changes, [
      <String>[],
      ['a', 'b'],
    ]);
  });

  testWidgets('keeps the last visible group visible', (tester) async {
    final changes = await show(tester, hidden: ['b', 'c']);

    expect(find.text('At least one group must stay visible.'), findsOneWidget);
    await tester.tap(find.text('Choir'));
    await tester.pump();

    expect(changes, isEmpty);
  });

  testWidgets('the search shows the matching groups', (tester) async {
    final filter = Filter();
    await show(tester, filter: filter);

    filter.textFilter = 'you';
    await tester.pump();
    expect(find.text('Youth'), findsOneWidget);
    expect(find.text('Choir'), findsNothing);

    filter.textFilter = 'band';
    await tester.pump();
    expect(find.text('Youth'), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
  });
}

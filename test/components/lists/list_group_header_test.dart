import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/list_group_header.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, ListGroupHeader header) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Material(child: header),
        ),
      );

  testWidgets('shows the label and the detail below', (tester) async {
    await pump(
      tester,
      const ListGroupHeader(label: '24.12.2026 - Thursday', detail: 'Advent'),
    );

    expect(
      tester.getTopLeft(find.text('Advent')).dy,
      greaterThan(tester.getTopLeft(find.text('24.12.2026 - Thursday')).dy),
    );
  });

  testWidgets('shows no filter button, if it does not filter', (tester) async {
    await pump(tester, const ListGroupHeader(label: 'Group'));

    expect(find.byIcon(Symbols.filter_list_rounded), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('filters only with the filter button', (tester) async {
    var tapped = 0;
    await pump(tester, ListGroupHeader(label: 'Group', onTap: () => tapped++));

    await tester.tap(find.text('Group'));
    expect(tapped, 0);

    await tester.tap(find.byTooltip('Filter by this group'));
    expect(tapped, 1);
  });
}

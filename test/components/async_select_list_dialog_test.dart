import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/async_select_list_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/model_list.dart';

void main() {
  Future<Object? Function()> open(WidgetTester tester, bool? excluded) async {
    Object? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog(
              context: context,
              builder: (_) => AsyncSelectListDialog(
                loadData: ({filter, offset, take}) async => ModelList([], 0, 0),
                initialSelected: const ['a'],
                initialExcluded: excluded,
              ),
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

  testWidgets('the filter icon inverts the selection', (tester) async {
    final result = await open(tester, false);
    expect(find.byIcon(Symbols.filter_alt_off), findsNothing);
    expect(find.byIcon(Symbols.filter_list_alt), findsOneWidget);

    await tester.tap(find.byIcon(Symbols.filter_list_alt));
    await tester.pump();
    expect(find.byIcon(Symbols.filter_alt_off), findsOneWidget);
    expect(find.byIcon(Symbols.filter_list_alt), findsNothing);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    final (values, excluded) = result() as (List<dynamic>, bool);
    expect(values, ['a']);
    expect(excluded, isTrue);
  });

  testWidgets('lists, which cannot be inverted, show the icon only', (
    tester,
  ) async {
    final result = await open(tester, null);
    expect(find.byIcon(Symbols.filter_list_alt), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result(), ['a']);
  });
}

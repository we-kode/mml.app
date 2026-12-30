import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/async_select_list_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/model_list.dart';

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
    expect(find.byIcon(Symbols.filter_list_off), findsNothing);
    expect(find.byIcon(Symbols.filter_list), findsOneWidget);

    await tester.tap(find.byIcon(Symbols.filter_list));
    await tester.pump();
    expect(find.byIcon(Symbols.filter_list_off), findsOneWidget);
    expect(find.byIcon(Symbols.filter_list), findsNothing);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    final (values, excluded) = result() as (List<dynamic>, bool);
    expect(values, ['a']);
    expect(excluded, isTrue);
  });

  testWidgets('lists, which cannot be inverted, show no invert button', (
    tester,
  ) async {
    final result = await open(tester, null);
    expect(find.byIcon(Symbols.filter_list), findsNothing);
    expect(find.byType(IconButton), findsNothing);

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result(), ['a']);
  });

  testWidgets('takes the whole screen on phones', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final result = await open(tester, null);

    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.getSize(find.byType(Scaffold).last), const Size(360, 720));

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result(), ['a']);
  });
}

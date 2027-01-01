import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/models/share/share_action.dart';

void main() {
  Future<void> show(WidgetTester tester, FilterAppBar appBar) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: appBar),
      ),
    );
  }

  testWidgets(
    'shows the share action as soon as it becomes visible, also after the app bar was recreated',
    (tester) async {
      final selection = SelectedItemsAction(const Icon(Symbols.star))
        ..count = 1000
        ..enabled = true;
      await show(
        tester,
        FilterAppBar(
          title: 'records',
          listAction: selection,
          shareAction: ShareAction(),
        ),
      );

      // The router recreates the app bar with a new share action.
      final shareAction = ShareAction();
      await show(
        tester,
        FilterAppBar(
          title: 'records',
          listAction: selection,
          shareAction: shareAction,
        ),
      );
      expect(find.byTooltip('Share download link'), findsNothing);

      shareAction.visible = true;
      await tester.pump();

      expect(find.byTooltip('Share download link'), findsOneWidget);
    },
  );

  testWidgets('forgets the actions of a recreated app bar', (tester) async {
    final oldSelection = SelectedItemsAction(const Icon(Symbols.star));
    final oldExport = ExportAction();
    await show(
      tester,
      FilterAppBar(
        title: 'records',
        listAction: oldSelection,
        exportAction: oldExport,
      ),
    );
    await show(
      tester,
      FilterAppBar(
        title: 'records',
        listAction: SelectedItemsAction(const Icon(Symbols.star)),
        exportAction: ExportAction(),
      ),
    );
    await tester.pumpWidget(const SizedBox());

    // Updates of the old actions must not reach the disposed app bar.
    oldSelection.count = 1;
    oldExport.actionPerformed = true;

    expect(tester.takeException(), isNull);
  });

  testWidgets('the search button opens the search in place of the title', (
    tester,
  ) async {
    final bar = FilterAppBar(title: 'records', enableFilter: true);
    await show(tester, bar);
    expect(find.text('Records'), findsOneWidget);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    // the same search bar as on the other screens
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'choir');
    expect(bar.filter.textFilter, 'choir');
    expect(find.text('Records'), findsNothing);

    await tester.tap(find.byTooltip('back'));
    await tester.pumpAndSettle();
    expect(bar.filter.textFilter, '');
    expect(find.text('Records'), findsOneWidget);
  });

  testWidgets('a search set from outside opens the field', (tester) async {
    final bar = FilterAppBar(title: 'records', enableFilter: true);
    await show(tester, bar);

    bar.filter.textFilter = 'shared';
    await tester.pump();

    expect(find.widgetWithText(TextField, 'shared'), findsOneWidget);
  });

  testWidgets('the bar of another screen shows its title, not the search', (
    tester,
  ) async {
    // the main view keys each screen's bar like this
    Widget keyed(FilterAppBar bar) =>
        KeyedSubtree(key: ObjectKey(bar), child: bar);
    final records = FilterAppBar(title: 'records', enableFilter: true);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: keyed(records)),
      ),
    );
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: keyed(FilterAppBar(title: 'settings', enableFilter: true)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SearchBar), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
  });

  testWidgets('a bar shown again keeps its entered search', (tester) async {
    final bar = FilterAppBar(title: 'records', enableFilter: true);
    bar.filter.textFilter = 'choir';
    await show(tester, bar);

    expect(find.widgetWithText(TextField, 'choir'), findsOneWidget);
  });

  testWidgets('shows the actions for the selection only while selecting', (
    tester,
  ) async {
    final selection = SelectedItemsAction(const Icon(Symbols.delete));
    final bar = FilterAppBar(title: 'playlist', listAction: selection);
    bar.selectionActions.value = [
      IconButton(
        tooltip: 'Play',
        onPressed: () {},
        icon: const Icon(Symbols.play_arrow),
      ),
    ];
    await show(tester, bar);
    expect(find.byTooltip('Play'), findsNothing);

    selection.enabled = true;
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);

    bar.selectionActions.value = const [];
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsNothing);
  });

  testWidgets('hides the search while items are selected', (tester) async {
    final selection = SelectedItemsAction(const Icon(Symbols.star))
      ..enabled = true;
    await show(
      tester,
      FilterAppBar(title: 'records', enableFilter: true, listAction: selection),
    );

    expect(find.byTooltip('Search'), findsNothing);
  });
}

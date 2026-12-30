import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/lists/async_list_view.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  const count = 400;

  Future<void> show(
    WidgetTester tester,
    Future<ModelList> Function(int offset, int take) load, {
    bool covered = false,
  }) async {
    Route<void> page(Widget child) =>
        PageRouteBuilder(pageBuilder: (_, _, _) => child);
    final list = AsyncListView(
      title: 'items',
      loadData: ({String? filter, int? offset, int? take, dynamic subfilter}) =>
          load(offset!, take!),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        onGenerateRoute: (_) => page(list),
        onGenerateInitialRoutes: (_) => [
          page(list),
          if (covered) page(const Scaffold(body: Text('Top'))),
        ],
      ),
    );
  }

  testWidgets('shows loading rows, when the first load has no items', (
    tester,
  ) async {
    await show(tester, (offset, take) async => ModelList([], offset, count));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(Shimmer), findsWidgets);
  });

  testWidgets('measures the rows, when the list is shown after being covered', (
    tester,
  ) async {
    await show(
      tester,
      (offset, take) async => ModelList([], offset, count),
      covered: true,
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(Shimmer), findsWidgets);
  });
}

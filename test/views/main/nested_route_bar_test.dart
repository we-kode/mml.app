import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/main/main.dart';
import 'package:mml_app/views/main/main.dart';

void main() {
  final navigator = GlobalKey<NavigatorState>();

  Future<void> show(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: MaterialApp(
            home: Navigator(
              key: navigator,
              observers: [NestedRouteObserver(vm: MainViewModel())],
              onGenerateRoute: (_) =>
                  MaterialPageRoute(builder: (_) => const SizedBox()),
            ),
          ),
        ),
      );

  Route<void> route(Object arguments, {ValueChanged<FilterAppBar?>? built}) =>
      PageRouteBuilder(
        settings: RouteSettings(name: '/page', arguments: arguments),
        pageBuilder: (context, _, _) {
          built?.call(RouterService.barOf(context));
          return const SizedBox();
        },
      );

  testWidgets('going back shows the bar of the subroute again', (tester) async {
    await show(tester);
    final settings = FilterAppBar(title: 'settings');
    navigator.currentState!.push(route(NavigationArguments(settings)));
    await tester.pumpAndSettle();
    navigator.currentState!.push(
      route(SubrouteArguments(titleOf: (_) => 'Licenses')),
    );
    await tester.pumpAndSettle();
    final licenses = MainViewModel.appBar;

    navigator.currentState!.push(
      route(SubrouteArguments(titleOf: (_) => 'args')),
    );
    await tester.pumpAndSettle();
    expect(MainViewModel.appBar, isNot(licenses));

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(MainViewModel.appBar, same(licenses));

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(MainViewModel.appBar, same(settings));
  });

  testWidgets('a page below keeps its own bar when it is built again', (
    tester,
  ) async {
    await show(tester);
    final playlists = FilterAppBar(title: 'playlist');
    final barsOfPlaylists = <FilterAppBar?>[];
    navigator.currentState!.push(
      route(NavigationArguments(playlists), built: barsOfPlaylists.add),
    );
    await tester.pumpAndSettle();
    navigator.currentState!.push(
      route(NavigationArguments(FilterAppBar(title: 'settings'))),
    );
    await tester.pumpAndSettle();

    // e.g. the language or the text size changes
    await show(tester, textScale: 1.5);
    await tester.pumpAndSettle();

    expect(barsOfPlaylists.length, greaterThan(1));
    expect(barsOfPlaylists, everyElement(same(playlists)));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/theme/wkd_fade_through.dart';
import 'package:mml_app/view_models/settings/faq.dart';
import 'package:mml_app/view_models/settings/license.dart';
import 'package:mml_app/view_models/settings/licenses_overview.dart';
import 'package:mml_app/theme/wkd_page_transitions_builder.dart';

void main() {
  // the tiles lie directly in the route, as in the settings
  Widget tiles() => ListView(
    children: [ListTile(title: const Text('Tile'), onTap: () {})],
  );

  testWidgets('list tiles in an area of the fade through keep their ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (_) => PageRouteBuilder(
          pageBuilder: (_, _, _) => tiles(),
          transitionDuration: wkdFadeThroughDuration,
          transitionsBuilder: wkdFadeThrough,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Tile'), findsOneWidget);
  });

  testWidgets('subpages lie on a surface, so no ink of the page below shows', (
    tester,
  ) async {
    final routes = RouterService.getInstance().getNestedRoutes(args: 'text');
    for (final name in [
      LicensesOverviewViewModel.route,
      LicenseViewModel.route,
      FAQViewModel.route,
    ]) {
      late Widget page;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => page = routes[name]!.transitionsBuilder(
              context,
              kAlwaysCompleteAnimation,
              kAlwaysDismissedAnimation,
              const SizedBox(),
            ),
          ),
        ),
      );
      expect(page, isA<Material>(), reason: name);
    }
  });

  testWidgets('list tiles on a page that slides in keep their ink', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {TargetPlatform.android: WkdPageTransitionsBuilder()},
          ),
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => tiles())),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Tile'), findsOneWidget);
  });
}

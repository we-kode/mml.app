import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/filter/filter_dialog_frame.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_theme.dart';

void main() {
  testWidgets('the bar of a phone keeps its color, when the list scrolls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = wkdTheme(darkColorScheme, darkStatusColors);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: FilterDialogFrame(
          title: 'Artist',
          onApply: () {},
          child: ListView(
            children: [for (var i = 0; i < 50; i++) Text('Artist $i')],
          ),
        ),
      ),
    );

    Color bar() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(AppBar),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;
    final before = bar();

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(bar(), before);
    expect(bar(), theme.colorScheme.surface);
  });
}

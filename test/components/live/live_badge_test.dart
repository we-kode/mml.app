import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_badge.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_theme.dart';

void main() {
  Future<BoxDecoration> pump(WidgetTester tester, bool live) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: wkdTheme(lightColorScheme, lightStatusColors),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: LiveBadge(live: live),
      ),
    );
    return tester.widget<Container>(find.byType(Container)).decoration!
        as BoxDecoration;
  }

  testWidgets('shows a sending livestream in the success color', (
    tester,
  ) async {
    final decoration = await pump(tester, true);

    expect(decoration.color, lightStatusColors.success);
    expect(find.textContaining('LIVE'), findsOneWidget);
  });

  testWidgets('shows an offline livestream outlined', (tester) async {
    final decoration = await pump(tester, false);

    expect(decoration.color, isNull);
    expect(decoration.border, isNotNull);
  });
}

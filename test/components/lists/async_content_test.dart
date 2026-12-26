import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

void main() {
  testWidgets('loads again in a new language and keeps the content meanwhile', (
    tester,
  ) async {
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(locale.dispose);
    final loads = <Completer<String>>[];
    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, value, _) => MaterialApp(
          locale: value,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (screen) => AsyncContent<String>(
                load: () {
                  final load = Completer<String>();
                  loads.add(load);
                  return load.future.then(
                    (_) => AppLocalizations.of(screen)!.reload,
                  );
                },
                builder: (context, data) => Text(data),
              ),
            ),
          ),
        ),
      ),
    );
    loads.last.complete('');
    await tester.pumpAndSettle();
    expect(find.text('Reload'), findsOneWidget);

    locale.value = const Locale('de');
    await tester.pump();
    expect(loads, hasLength(2));
    expect(find.text('Reload'), findsOneWidget);

    loads.last.complete('');
    await tester.pumpAndSettle();
    expect(find.text('Neu laden'), findsOneWidget);
  });
}

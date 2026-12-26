import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/intro_stage.dart';

void main() {
  late PageController controller;

  Future<void> pump(WidgetTester tester) async {
    controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(height: 300, child: IntroStage(controller: controller)),
              Expanded(
                child: PageView(
                  controller: controller,
                  children: [
                    for (var page = 0; page < 4; page++) Text('$page'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> goTo(WidgetTester tester, int page) async {
    controller.jumpToPage(page);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('shows the scene of each page', (tester) async {
    await pump(tester);
    expect(find.byIcon(Symbols.headphones_rounded), findsOneWidget);
    expect(find.byIcon(Symbols.pause_rounded), findsNothing);

    await goTo(tester, 2);
    expect(find.byIcon(Symbols.headphones_rounded), findsNothing);
    expect(find.byIcon(Symbols.pause_rounded), findsOneWidget);
    expect(find.byIcon(Symbols.star_rounded), findsNothing);

    await goTo(tester, 3);
    expect(find.byIcon(Symbols.pause_rounded), findsNothing);
    expect(find.byIcon(Symbols.star_rounded), findsOneWidget);
    expect(find.byIcon(Symbols.download_done_rounded), findsOneWidget);
  });

  testWidgets('saves again after leaving the last page', (tester) async {
    await pump(tester);
    await goTo(tester, 3);
    await goTo(tester, 2);
    expect(find.byIcon(Symbols.download_done_rounded), findsNothing);

    controller.jumpToPage(3);
    await tester.pump();
    expect(find.byIcon(Symbols.download_rounded), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byIcon(Symbols.download_done_rounded), findsOneWidget);
  });

  testWidgets('is hidden from screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    expect(
      find.descendant(
        of: find.byType(IntroStage),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/key_generation_animation.dart';

void main() {
  testWidgets('shows the key while it turns', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox.square(dimension: 200, child: KeyGenerationAnimation()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byIcon(Symbols.key_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

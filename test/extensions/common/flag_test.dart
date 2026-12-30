import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/extensions/common/flag.dart';

void main() {
  testWidgets('shows codes without a flag smaller than the text', (
    tester,
  ) async {
    late TextSpan span;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            span = 'Deutsch/Tatarisch/Udmurtisch/Musik'.asFlagSpan(context);
            return Text.rich(
              span,
              style: Theme.of(context).textTheme.bodyMedium,
            );
          },
        ),
      ),
    );

    final sizes = {
      for (final part in span.children!.cast<TextSpan>())
        part.text: part.style?.fontSize,
    };
    expect(span.toPlainText(), '🇩🇪 TT UDM 🎻');
    expect(sizes, {'🇩🇪': null, ' ': null, 'TT': 9.9, 'UDM': 9.9, '🎻': null});
  });
}

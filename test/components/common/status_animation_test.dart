import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/check_animation.dart';
import 'package:mml_app/components/common/error_animation.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_theme.dart';

void main() {
  for (final (name, build) in [
    ('check', (Future<void> Function() stop) => CheckAnimation(onStop: stop)),
    ('error', (Future<void> Function() stop) => ErrorAnimation(onStop: stop)),
  ]) {
    testWidgets('the $name animation may leave the page at its end', (
      tester,
    ) async {
      final left = Completer<void>();
      var stopped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: wkdTheme(lightColorScheme, lightStatusColors),
          home: build(() {
            stopped = true;
            return left.future;
          }),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      for (var i = 0; i < 100 && !stopped; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(stopped, isTrue);

      await tester.pumpWidget(const SizedBox());
      left.complete();
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  }
}

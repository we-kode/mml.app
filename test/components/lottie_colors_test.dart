import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

void main() {
  const animations = [
    'assets/animations/check.json',
    'assets/animations/error.json',
    'assets/animations/intro_fav.json',
    'assets/animations/intro_play.json',
    'assets/animations/intro_scan.json',
    'assets/animations/lock.json',
    'assets/animations/soundwave.json',
  ];

  for (final asset in animations) {
    test('$asset names all shapes, so colors can be replaced', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final json = jsonDecode(await rootBundle.loadString(asset));
      final unnamed = <String>[];
      void walk(Object? node) {
        if (node is Map) {
          if (node['ty'] is String && node['nm'] == null) {
            unnamed.add(node['ty'] as String);
          }
          node.values.forEach(walk);
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk(json);
      expect(unnamed, isEmpty);
    });
  }

  testWidgets('the soundwave plays with replaced colors', (tester) async {
    final composition = await tester.runAsync(
      () async => LottieComposition.fromBytes(
        (await rootBundle.load('assets/animations/soundwave.json')).buffer
            .asUint8List(),
      ),
    );
    await tester.pumpWidget(
      Lottie(
        composition: composition,
        delegates: lottieColors({lottieAccent: const Color(0xFF00FF00)}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}

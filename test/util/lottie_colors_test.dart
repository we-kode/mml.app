import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:lottie/src/value/lottie_frame_info.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Returns the colors of the fills and strokes of the Lottie file at [path]
/// rounded like the Lottie parser does.
Set<int> assetColors(String path) {
  final colors = <int>{};
  void walk(Object? node) {
    if (node is Map) {
      final color = node['c'];
      final value = color is Map ? color['k'] : null;
      if (['fl', 'st'].contains(node['ty']) &&
          value is List &&
          value.first is num) {
        final rgb = value.take(3).map((c) => ((c as num) * 255).round());
        colors.add(rgb.fold(0, (color, c) => color << 8 | c));
      }
      node.values.forEach(walk);
    } else if (node is List) {
      node.forEach(walk);
    }
  }

  walk(jsonDecode(File(path).readAsStringSync()));
  return colors;
}

Color resolve(Map<Color, Color> colors, Color start, [Color? end]) {
  final delegate = lottieColors(colors).values!.first as ValueDelegate<Color>;
  return delegate.callback!(
    LottieFrameInfo<Color>(0, 1, start, end ?? start, 0.5, 0.5, 0.5),
  );
}

void main() {
  test('replaces mapped colors and keeps their opacity', () {
    expect(
      resolve({lottieRed: lightColorScheme.error}, lottieRed),
      lightColorScheme.error,
    );
    expect(
      resolve({
        lottieRed: lightColorScheme.error,
      }, lottieRed.withValues(alpha: 0.5)).a,
      closeTo(0.5, 0.01),
    );
  });

  test('keeps and interpolates colors without replacement', () {
    expect(
      resolve(
        {lottieRed: lightColorScheme.error},
        const Color(0xFF000000),
        const Color(0xFFFFFFFF),
      ),
      Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5),
    );
  });

  test('the replaced colors are the colors of the animations', () {
    int rgb(Color color) => color.toARGB32() & 0xFFFFFF;
    final expected = {
      'check': {lottieGreen, lottieWhite, lottieGrey},
      'error': {lottieRed, lottieWhite, lottieLightGrey},
      'lock': {lottieAccent, lottieWhite},
      'soundwave': {lottieAccent},
      'intro_scan': {lottieAccent, lottieMediumGrey},
      'intro_fav': {lottieSilver, lottieMediumGrey},
      'intro_play': {
        lottieSilver,
        lottiePaleGrey,
        lottieBlack,
        lottieDarkGreen,
      },
    };
    for (final entry in expected.entries) {
      expect(
        assetColors('assets/animations/${entry.key}.json'),
        containsAll(entry.value.map(rgb)),
        reason: entry.key,
      );
    }
  });
}

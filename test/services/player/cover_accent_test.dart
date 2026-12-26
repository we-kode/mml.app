import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/services/player/cover_accent.dart';

void main() {
  test('tints only the accents of the app with the colors of the cover', () {
    final theme = ThemeData(colorScheme: const ColorScheme.dark());
    final cover = ColorScheme.fromSeed(
      seedColor: const Color(0xFFAA5500),
      brightness: Brightness.dark,
    );

    final tinted = CoverAccent.apply(theme, cover).colorScheme;

    expect(tinted.primary, cover.primary);
    expect(tinted.tertiary, cover.tertiary);
    expect(tinted.secondaryContainer, cover.primaryContainer);
    expect(tinted.onSecondaryContainer, cover.onPrimaryContainer);
    expect(tinted.surface, theme.colorScheme.surface);
    expect(tinted.onSurface, theme.colorScheme.onSurface);
  });

  test('keeps the colors of the app without a cover', () async {
    final theme = ThemeData(colorScheme: const ColorScheme.dark());

    expect(await CoverAccent.load(null, Brightness.dark), isNull);
    expect(await CoverAccent.load('', Brightness.dark), isNull);
    expect(CoverAccent.apply(theme, null), same(theme));
  });
}

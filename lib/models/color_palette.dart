import 'package:material_ui/material_ui.dart';
import 'package:mml_app/lib_color_schemes.g.dart';

/// Color palettes the user can choose for the app.
enum ColorPalette {
  /// Colors of the WeKoDe design system, the default.
  wekode(null),

  /// Colors of the operating system, e.g. Material You on Android.
  system(null),

  /// Turquoise palette.
  ocean(oceanSeed),

  /// Green palette.
  forest(forestSeed),

  /// Violet palette.
  violet(violetSeed),

  /// Red palette.
  coral(coralSeed),

  /// Orange palette.
  amber(amberSeed),

  /// Pink palette.
  rose(roseSeed),

  /// Sky blue palette.
  sky(skySeed),

  /// Indigo palette.
  indigo(indigoSeed),

  /// Olive palette.
  olive(oliveSeed),

  /// Yellow palette.
  sun(sunSeed),

  /// Blue grey palette.
  graphite(graphiteSeed),

  /// Brown palette.
  cocoa(cocoaSeed);

  /// Color the palette is generated from or null for the fixed palettes.
  final Color? seed;

  const ColorPalette(this.seed);

  /// Returns the palette stored under [name] or [wekode], if it is unknown.
  static ColorPalette parse(String? name) => ColorPalette.values.firstWhere(
    (palette) => palette.name == name,
    orElse: () => wekode,
  );

  /// Returns the color scheme of the palette with the given [brightness].
  /// The [system] palette is resolved by the appearance service, so it
  /// returns the WeKoDe colors here.
  ColorScheme scheme(Brightness brightness) {
    if (seed != null) {
      return ColorScheme.fromSeed(seedColor: seed!, brightness: brightness);
    }
    return brightness == Brightness.dark ? darkColorScheme : lightColorScheme;
  }
}

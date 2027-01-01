import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/settings/color_palette.dart';

/// Icon and name of a [ColorPalette] in the settings.
extension ColorPaletteDisplay on ColorPalette {
  /// Returns the icon of the palette, a dot in its primary color with the
  /// given [brightness].
  Icon icon(Brightness brightness) => this == ColorPalette.system
      ? const Icon(Symbols.wallpaper)
      : Icon(Symbols.circle, fill: 1, color: scheme(brightness).primary);

  /// Returns the translated name of the palette.
  String label(AppLocalizations locales) => switch (this) {
    ColorPalette.wekode => locales.paletteWekode,
    ColorPalette.system => locales.paletteSystem,
    ColorPalette.ocean => locales.paletteOcean,
    ColorPalette.forest => locales.paletteForest,
    ColorPalette.violet => locales.paletteViolet,
    ColorPalette.coral => locales.paletteCoral,
    ColorPalette.amber => locales.paletteAmber,
    ColorPalette.rose => locales.paletteRose,
    ColorPalette.sky => locales.paletteSky,
    ColorPalette.indigo => locales.paletteIndigo,
    ColorPalette.olive => locales.paletteOlive,
    ColorPalette.sun => locales.paletteSun,
    ColorPalette.graphite => locales.paletteGraphite,
    ColorPalette.cocoa => locales.paletteCocoa,
  };
}

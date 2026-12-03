import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/wkd_status_colors.dart';

/// Light color scheme of the WeKoDe design system.
const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0E42A0),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD8E2FF),
  onPrimaryContainer: Color(0xFF001A41),
  secondary: Color(0xFF4A5567),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFD7E3F7),
  onSecondaryContainer: Color(0xFF101C2B),
  tertiary: Color(0xFF335B66),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFBFE9F7),
  onTertiaryContainer: Color(0xFF001F27),
  error: Color(0xFF93000A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFF8F9FC),
  onSurface: Color(0xFF191C20),
  onSurfaceVariant: Color(0xFF43474E),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF2F3F9),
  surfaceContainer: Color(0xFFECEEF4),
  surfaceContainerHigh: Color(0xFFE6E8EE),
  surfaceContainerHighest: Color(0xFFE1E2E8),
  outline: Color(0xFF686C74),
  outlineVariant: Color(0xFFC3C6CF),
  inverseSurface: Color(0xFF2E3036),
  onInverseSurface: Color(0xFFEFF0F7),
  inversePrimary: Color(0xFFB3C6E8),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFF0E42A0),
  scrim: Color(0xFF000000),
);

/// Dark color scheme of the WeKoDe design system.
const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFB3C6E8),
  onPrimary: Color(0xFF002E69),
  primaryContainer: Color(0xFF004494),
  onPrimaryContainer: Color(0xFFD8E2FF),
  secondary: Color(0xFFBBC7DB),
  onSecondary: Color(0xFF253140),
  secondaryContainer: Color(0xFF3B4858),
  onSecondaryContainer: Color(0xFFD7E3F7),
  tertiary: Color(0xFFA3CDDB),
  onTertiary: Color(0xFF033640),
  tertiaryContainer: Color(0xFF214C57),
  onTertiaryContainer: Color(0xFFBFE9F7),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF111318),
  onSurface: Color(0xFFE1E2E8),
  onSurfaceVariant: Color(0xFFC3C6CF),
  surfaceContainerLowest: Color(0xFF0C0E13),
  surfaceContainerLow: Color(0xFF191C20),
  surfaceContainer: Color(0xFF1D2024),
  surfaceContainerHigh: Color(0xFF282A2F),
  surfaceContainerHighest: Color(0xFF33353A),
  outline: Color(0xFF8D9199),
  outlineVariant: Color(0xFF43474E),
  inverseSurface: Color(0xFFE1E2E8),
  onInverseSurface: Color(0xFF2E3036),
  inversePrimary: Color(0xFF0E42A0),
  shadow: Color(0xFF000000),
  surfaceTint: Color(0xFFB3C6E8),
  scrim: Color(0xFF000000),
);

/// Light status colors of the WeKoDe design system.
const lightStatusColors = WkdStatusColors(
  success: Color(0xFF11522A),
  onSuccess: Color(0xFFFFFFFF),
  successContainer: Color(0xFFC4EFCB),
  onSuccessContainer: Color(0xFF00210C),
  warning: Color(0xFF5A4200),
  onWarning: Color(0xFFFFFFFF),
  warningContainer: Color(0xFFFFDF9E),
  onWarningContainer: Color(0xFF261A00),
);

/// Dark status colors of the WeKoDe design system.
const darkStatusColors = WkdStatusColors(
  success: Color(0xFF8FD89C),
  onSuccess: Color(0xFF003919),
  successContainer: Color(0xFF005226),
  onSuccessContainer: Color(0xFFA5F4B3),
  warning: Color(0xFFF5BF48),
  onWarning: Color(0xFF402D00),
  warningContainer: Color(0xFF5C4300),
  onWarningContainer: Color(0xFFFFDF9E),
);

/// Seed of the ocean palette.
const oceanSeed = Color(0xFF00838F);

/// Seed of the forest palette.
const forestSeed = Color(0xFF2E7D32);

/// Seed of the violet palette.
const violetSeed = Color(0xFF6A1B9A);

/// Seed of the coral palette.
const coralSeed = Color(0xFFD84315);

/// Seed of the amber palette.
const amberSeed = Color(0xFFFF8F00);

/// Seed of the rose palette.
const roseSeed = Color(0xFFC2185B);

/// Seed of the sky palette.
const skySeed = Color(0xFF0288D1);

/// Seed of the indigo palette.
const indigoSeed = Color(0xFF3949AB);

/// Seed of the olive palette.
const oliveSeed = Color(0xFF827717);

/// Seed of the sun palette.
const sunSeed = Color(0xFFF9A825);

/// Seed of the graphite palette.
const graphiteSeed = Color(0xFF546E7A);

/// Seed of the cocoa palette.
const cocoaSeed = Color(0xFF6D4C41);

/// Colors of the Lottie animations in the assets, which are replaced by colors
/// of the theme at runtime.
const lottieBlue = Color(0xFF245FA6);

/// See [lottieBlue].
const lottieAccent = Color(0xFF1A66B3);

/// See [lottieBlue].
const lottieGreen = Color(0xFF3B6A00);

/// See [lottieBlue].
const lottieDarkGreen = Color(0xFF336600);

/// See [lottieBlue].
const lottieRed = Color(0xFFBA1A1A);

/// See [lottieBlue].
const lottieWhite = Color(0xFFFFFFFF);

/// See [lottieBlue].
const lottieBlack = Color(0xFF000000);

/// See [lottieBlue].
const lottieOutline = Color(0xFF74777F);

/// See [lottieBlue].
const lottieGrey = Color(0xFF94998F);

/// See [lottieBlue].
const lottieMediumGrey = Color(0xFF808080);

/// See [lottieBlue].
const lottieSilver = Color(0xFFCCCCCC);

/// See [lottieBlue].
const lottieLightGrey = Color(0xFFE1E0E0);

/// See [lottieBlue].
const lottiePaleGrey = Color(0xFFE6E6E6);

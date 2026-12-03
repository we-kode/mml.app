import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Animation for the records intro screen.
class IntroRecordsAnimation extends StatelessWidget {
  /// Initializes the animation.
  const IntroRecordsAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.introPlay,
      delegates: lottieColors({
        lottieSilver: colors.outlineVariant,
        lottiePaleGrey: colors.surfaceContainerHigh,
        lottieBlack: colors.onSurface,
        lottieDarkGreen: colors.primary,
      }),
      repeat: true,
      animate: true,
      fit: BoxFit.contain,
    );
  }
}

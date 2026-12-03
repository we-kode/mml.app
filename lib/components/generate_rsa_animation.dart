import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Animation for the rsa key generation.
class GenerateRSAAnimation extends StatelessWidget {
  /// Initializes the animation.
  const GenerateRSAAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.lock,
      delegates: lottieColors({
        lottieAccent: colors.primary,
        lottieWhite: colors.onPrimary,
      }),
      repeat: true,
      animate: true,
      fit: BoxFit.contain,
    );
  }
}

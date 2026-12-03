import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Animation for the livestream.
class SoundwaveAnimation extends StatelessWidget {
  /// Whether the animation is running.
  final bool animate;

  /// Initializes the animation.
  const SoundwaveAnimation({super.key, this.animate = true});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.soundwave,
      delegates: lottieColors({lottieAccent: colors.primary}),
      repeat: true,
      animate: animate,
      fit: BoxFit.contain,
    );
  }
}

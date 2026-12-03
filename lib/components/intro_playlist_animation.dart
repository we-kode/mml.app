import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Animation for the playlist intro screen.
class IntroPlaylistAnimation extends StatelessWidget {
  /// Initializes the animation.
  const IntroPlaylistAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.introFav,
      delegates: lottieColors({
        lottieSilver: colors.outlineVariant,
        lottieMediumGrey: colors.outline,
      }),
      repeat: true,
      animate: true,
      fit: BoxFit.contain,
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/status_animation.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_status_colors.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Animation for a check symbol.
class CheckAnimation extends StatelessWidget {
  /// [StopFunction] called, when animation ends.
  final StopFunction? onStop;

  /// Initializes the animation.
  const CheckAnimation({super.key, this.onStop});

  @override
  Widget build(BuildContext context) {
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    return StatusAnimation(
      asset: Assets.animations.check,
      delegates: lottieColors({
        lottieGreen: status.success,
        lottieWhite: status.onSuccess,
        lottieGrey: Theme.of(context).colorScheme.outline,
      }),
      onStop: onStop,
    );
  }
}

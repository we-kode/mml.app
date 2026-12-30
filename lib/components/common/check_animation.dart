import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/lib_color_schemes.g.dart';
import 'package:mml_app/theme/wkd_status_colors.dart';
import 'package:mml_app/util/lottie_colors.dart';

/// Function called when animation ends.
typedef StopFunction = Future Function();

/// Animation for a check symbol.
class CheckAnimation extends StatefulWidget {
  /// [StopFunction] called, when animation ends.
  final StopFunction? onStop;

  /// Initializes the animation.
  const CheckAnimation({super.key, this.onStop});

  @override
  CheckAnimationState createState() => CheckAnimationState();
}

/// State of the [CheckAnimation].
class CheckAnimationState extends State<CheckAnimation>
    with SingleTickerProviderStateMixin {
  /// Controller for playback
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        if (widget.onStop != null) {
          await widget.onStop!();
        }
        if (mounted) {
          setState(() => {});
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = Theme.of(context).extension<WkdStatusColors>()!;
    final colors = Theme.of(context).colorScheme;
    return Lottie.asset(
      Assets.animations.check,
      delegates: lottieColors({
        lottieGreen: status.success,
        lottieWhite: status.onSuccess,
        lottieGrey: colors.outline,
      }),
      controller: _controller,
      repeat: false,
      onLoaded: (composition) {
        _controller.duration = composition.duration;
        _controller.forward(from: 0);
      },
      fit: BoxFit.contain,
    );
  }
}

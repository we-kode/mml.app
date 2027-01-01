import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Function called when animation ends.
typedef StopFunction = Future Function();

/// Animation, which is played once.
class StatusAnimation extends StatefulWidget {
  /// Path of the animation.
  final String asset;

  /// Colors of the animation.
  final LottieDelegates delegates;

  /// [StopFunction] called, when animation ends.
  final StopFunction? onStop;

  /// Initializes the animation.
  const StatusAnimation({
    super.key,
    required this.asset,
    required this.delegates,
    this.onStop,
  });

  @override
  State<StatusAnimation> createState() => _StatusAnimationState();
}

class _StatusAnimationState extends State<StatusAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        await widget.onStop?.call();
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
    return Lottie.asset(
      widget.asset,
      delegates: widget.delegates,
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

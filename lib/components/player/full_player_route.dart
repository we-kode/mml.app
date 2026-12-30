import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/mini_player_slot.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/view_models/player/player.dart';

/// Route of the full player, which slides up from the bottom above
/// everything. The screen below shows, while the player is dragged down.
class FullPlayerRoute extends PageRouteBuilder<void> {
  /// Initializes the route of the [player], which slides, if it [animates].
  FullPlayerRoute({required Widget player, required bool animates})
    : super(
        opaque: false,
        transitionDuration: animates ? WkdMotion.long : Duration.zero,
        reverseTransitionDuration: animates ? WkdMotion.long : Duration.zero,
        pageBuilder: (_, _, _) => player,
        transitionsBuilder: _slide,
      );

  // only moved and faded, so the pictures of the player are not painted again
  // on every frame
  static Widget _slide(
    BuildContext context,
    Animation<double> animation,
    Animation<double> _,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: WkdMotion.screenEnter,
      // slides away softly, without speeding up to the end
      reverseCurve: WkdMotion.change,
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        // minimized, it sinks only onto the mini player and dissolves
        // into it; ended, it slides away completely
        final minimizing =
            animation.status == AnimationStatus.reverse &&
            PlayerViewModel().isOpen;
        final begin = minimizing ? _landing(context) : 1.0;
        return FractionalTranslation(
          translation: Offset(0, begin * (1 - curved.value)),
          child: Opacity(
            opacity: minimizing ? (animation.value * 2).clamp(0.0, 1.0) : 1,
            child: child,
          ),
        );
      },
    );
  }

  // share of the height down to the top of the mini player
  static double _landing(BuildContext context) {
    final box =
        MiniPlayerSlot.anchor.currentContext?.findRenderObject() as RenderBox?;
    final height = MediaQuery.sizeOf(context).height;
    if (box == null || !box.attached || !box.hasSize || height <= 0) {
      return 1;
    }

    return (box.localToGlobal(Offset.zero).dy / height).clamp(0.0, 1.0);
  }
}

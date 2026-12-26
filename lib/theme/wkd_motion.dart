import 'package:material_ui/material_ui.dart';

/// Motion tokens of the app: calm durations and curves without overshoot.
abstract final class WkdMotion {
  /// Small changes, e.g. of a button, a chip or an icon.
  static const short = Duration(milliseconds: 300);

  /// Changes of an area, e.g. the content of the player or a list row.
  static const medium = Duration(milliseconds: 450);

  /// Screens moving in, e.g. the full player.
  static const long = Duration(milliseconds: 550);

  /// Curve of elements entering or growing.
  static const Curve enter = Curves.easeOutCubic;

  /// Curve of elements leaving or shrinking.
  static const Curve exit = Curves.easeInCubic;

  /// Curve of elements changing in place.
  static const Curve change = Curves.easeInOutCubic;

  /// Curve of screens moving in.
  static const Curve screenEnter = Curves.easeOutQuart;

  /// Transition of an [AnimatedSwitcher] fading its children. Unlike the
  /// default transition it does not take the key of the child, so a child
  /// coming back, while it still fades out, does not meet itself.
  static Widget fade(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: animation, child: child);

  /// Returns [duration] or none, if the user reduces the motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

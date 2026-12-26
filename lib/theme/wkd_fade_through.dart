import 'package:material_ui/material_ui.dart';

/// Duration of the fade through between the main areas of the app.
const Duration wkdFadeThroughDuration = Duration(milliseconds: 300);

/// Fade through of the main areas: the area left fades out, the new one fades
/// in and grows slightly on an opaque surface. Without motion it changes at
/// once.
Widget wkdFadeThrough(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (MediaQuery.disableAnimationsOf(context)) {
    return child;
  }

  final enter = CurvedAnimation(
    parent: animation,
    curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
  );
  final leave = CurvedAnimation(
    parent: secondaryAnimation,
    curve: const Interval(0, 0.35, curve: Curves.easeIn),
  );
  return FadeTransition(
    opacity: ReverseAnimation(leave),
    child: FadeTransition(
      opacity: enter,
      child: ScaleTransition(
        scale: Tween(begin: 0.94, end: 1.0).animate(enter),
        // a Material, so list tiles of the area keep their ink
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: child,
        ),
      ),
    ),
  );
}

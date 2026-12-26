import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';

/// Transition of pages: the new page slides in on an opaque surface, so the
/// page below never shows through. iOS keeps its native slide with the swipe
/// back.
class WkdPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Initializes the builder.
  const WkdPageTransitionsBuilder();

  static const _cupertino = CupertinoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // a Material, so list tiles of the page keep their ink
    final page = Material(
      color: Theme.of(context).colorScheme.surface,
      child: child,
    );
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return _cupertino.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        page,
      );
    }

    final curve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(curve),
      child: page,
    );
  }
}

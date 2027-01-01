import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';

/// Lets the [child] be dragged down: it follows the finger, shrinks towards
/// the mini player and springs back, if it is not dragged far enough.
class PlayerDrag extends StatefulWidget {
  /// Called, when the child was dragged far enough or swiped down.
  final VoidCallback onMinimize;

  /// The dragged player.
  final Widget child;

  /// Initializes the drag.
  const PlayerDrag({super.key, required this.onMinimize, required this.child});

  @override
  State<PlayerDrag> createState() => _PlayerDragState();
}

class _PlayerDragState extends State<PlayerDrag>
    with SingleTickerProviderStateMixin {
  /// Velocity of a swipe down, from which it returns to the mini player.
  static const double _swipeVelocity = 300;

  /// Share of the height, from which a released drag returns to the mini
  /// player.
  static const double _closeShare = 0.25;

  /// Spring moving the player back, if it was not dragged far enough
  /// (expressive spatial default of the design system).
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 0.8,
  );

  /// Distance, by which the player is dragged down.
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _dragUpdate(DragUpdateDetails details) =>
      _drag.value = max(0, _drag.value + details.delta.dy);

  void _dragEnd(DragEndDetails details, double height) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > _swipeVelocity || _drag.value > height * _closeShare) {
      widget.onMinimize();
      return;
    }

    _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, velocity));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      return GestureDetector(
        onVerticalDragUpdate: _dragUpdate,
        onVerticalDragEnd: (details) => _dragEnd(details, height),
        child: AnimatedBuilder(
          animation: _drag,
          builder: (context, child) {
            final share = height > 0
                ? (_drag.value / height).clamp(0.0, 1.0)
                : 0.0;
            return Transform.translate(
              offset: Offset(0, _drag.value),
              child: Transform.scale(
                scale: 1 - share * 0.15,
                alignment: Alignment.bottomCenter,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    WkdShape.extraLarge * min(1, share * 8),
                  ),
                  child: child,
                ),
              ),
            );
          },
          child: widget.child,
        ),
      );
    },
  );
}

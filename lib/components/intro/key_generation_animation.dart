import 'dart:math';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/morph_shape_painter.dart';

/// Animation while the security keys of the registration are generated: a
/// key in the middle and a light, which circles calmly around it.
class KeyGenerationAnimation extends StatefulWidget {
  /// Initializes the animation.
  const KeyGenerationAnimation({super.key});

  @override
  State<KeyGenerationAnimation> createState() => _KeyGenerationAnimationState();
}

class _KeyGenerationAnimationState extends State<KeyGenerationAnimation>
    with SingleTickerProviderStateMixin {
  static const int _dots = 12;

  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest.shortestSide;
          return Center(
            child: SizedBox.square(
              dimension: size,
              child: AnimatedBuilder(
                animation: _turn,
                builder: (context, child) => Stack(
                  alignment: Alignment.center,
                  children: [
                    child!,
                    for (var dot = 0; dot < _dots; dot++)
                      _dot(colors, size, dot),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: size * 0.9,
                      child: CustomPaint(
                        painter: MorphShapePainter(
                          bloom: 0,
                          rotation: 0,
                          color: colors.surfaceContainerHigh,
                        ),
                      ),
                    ),
                    Container(
                      width: size * 0.38,
                      height: size * 0.38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primary,
                      ),
                      child: Icon(
                        Symbols.key_rounded,
                        fill: 1,
                        size: size * 0.18,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dot(ColorScheme colors, double size, int dot) {
    final angle = 2 * pi * dot / _dots - pi / 2;
    final behind = (_turn.value - dot / _dots) % 1;
    final light = pow(1 - behind, 3).toDouble();
    final side = size * (0.035 + 0.02 * light);
    return Transform.translate(
      offset: Offset.fromDirection(angle, size * 0.31),
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(colors.outlineVariant, colors.primary, light),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Row of dots showing the [index] of the active page out of [count] pages.
/// The active dot is a filled pill, the others are outlined in [color].
class PageDots extends StatelessWidget {
  /// Size of a dot.
  static const double size = WkdSpace.s2;

  /// Width of the active dot, which grows to a pill.
  static const double activeWidth = WkdSpace.s6;

  static const Duration _grow = Duration(milliseconds: 250);

  /// Index of the active page.
  final int index;

  /// Number of pages.
  final int count;

  /// Color of the dots.
  final Color color;

  /// Label read by screen readers instead of the dots.
  final String semanticsLabel;

  /// Initializes the dots.
  const PageDots({
    super.key,
    required this.index,
    required this.count,
    required this.color,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var dot = 0; dot < count; dot++)
              AnimatedContainer(
                duration: _grow,
                curve: Curves.easeOutCubic,
                width: dot == index ? activeWidth : size,
                height: size,
                margin: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(WkdShape.full),
                  color: dot == index ? color : null,
                  border: Border.all(color: color),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

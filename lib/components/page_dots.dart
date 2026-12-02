import 'package:material_ui/material_ui.dart';

/// Row of dots showing the [index] of the active page out of [count] pages.
/// The active dot is filled, the others are outlined in [color].
class PageDots extends StatelessWidget {
  /// Size of a dot.
  static const double size = 8;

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
              Container(
                width: size,
                height: size,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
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

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Thin line of the [progress] of the played record in the colors of the
/// waveform: the played part blends from the primary to the tertiary color
/// over the whole line, the rest is drawn in the outline variant color.
class PlayerProgressLine extends StatelessWidget {
  /// Height of the line.
  static const double height = WkdSpace.s1;

  /// Played share from 0 to 1.
  final double progress;

  /// Initializes the line.
  const PlayerProgressLine({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final share = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(WkdShape.full),
      // the full width, so the played part grows from the start
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ColoredBox(
          color: colors.outlineVariant,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: share,
            heightFactor: 1,
            // the played part ends with the color of its place on the line
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.primary,
                    Color.lerp(colors.primary, colors.tertiary, share)!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

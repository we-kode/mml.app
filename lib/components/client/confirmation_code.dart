import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Large digits of the [code] with the [label] above, which an admin compares
/// or enters.
class ConfirmationCode extends StatelessWidget {
  /// Digits of the code.
  final String code;

  /// Description of the code.
  final String label;

  /// Initializes the code.
  const ConfirmationCode({super.key, required this.code, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      // read digit by digit instead of as a number
      label: '$label: ${code.split('').join(' ')}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: BorderRadius.circular(WkdShape.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: WkdSpace.s6,
            vertical: WkdSpace.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  code.split('').join(' '),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: colors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

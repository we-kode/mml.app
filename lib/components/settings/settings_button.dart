import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Tonal button over the whole row of the settings; a [danger]ous one is
/// shown in the error colors.
class SettingsButton extends StatelessWidget {
  /// Icon of the action.
  final IconData icon;

  /// Name of the action.
  final String label;

  /// Runs the action.
  final VoidCallback onPressed;

  /// Whether the action removes data, which can not be restored.
  final bool danger;

  /// Initializes the button.
  const SettingsButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(WkdSpace.s4),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          style: danger
              ? FilledButton.styleFrom(
                  backgroundColor: colors.errorContainer,
                  foregroundColor: colors.onErrorContainer,
                )
              : null,
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}

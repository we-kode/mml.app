import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Shows with an [icon] and a [text], that there is nothing to show.
class EmptyState extends StatelessWidget {
  /// Icon of the missing content.
  final IconData icon;

  /// Says, what is missing.
  final String text;

  /// Initializes the display.
  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(WkdSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: WkdSpace.s12),
          const SizedBox(height: WkdSpace.s2),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

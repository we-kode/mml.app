import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/theme/wkd_size.dart';

/// Tab of the full player in the shape of the chips of the app, filled with the
/// color of the cover, when it is chosen.
class PlayerAreaTab extends StatelessWidget {
  /// Icon of the area.
  final IconData icon;

  /// Name of the area.
  final String label;

  /// Whether the area is shown.
  final bool selected;

  /// Whether the area is not available, because shuffle is on.
  final bool disabled;

  /// Called, when the tab is tapped.
  final VoidCallback onTap;

  /// Initializes the tab.
  const PlayerAreaTab({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = disabled
        ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
        : selected
        ? theme.colorScheme.onSecondaryContainer
        : theme.colorScheme.onSurfaceVariant;
    final shape = BorderRadius.circular(WkdShape.extraSmall);
    return Tooltip(
      message: disabled
          ? AppLocalizations.of(context)!.playerUpNextShuffle
          : label,
      triggerMode: disabled
          ? TooltipTriggerMode.tap
          : TooltipTriggerMode.longPress,
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: shape,
          onTap: disabled ? null : onTap,
          child: AnimatedContainer(
            duration: WkdMotion.of(context, WkdMotion.short),
            curve: WkdMotion.change,
            height: WkdSpace.s8,
            padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.secondaryContainer
                  : theme.colorScheme.secondaryContainer.withValues(alpha: 0),
              borderRadius: shape,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: WkdSpace.s2,
              children: [
                Icon(
                  icon,
                  size: WkdSize.iconSmall,
                  color: color,
                  fill: selected ? 1 : 0,
                ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

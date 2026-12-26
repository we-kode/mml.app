import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/theme/wkd_status_colors.dart';

/// Plaque of a livestream: "● Live" in the success colors while it sends, an
/// outlined "Offline" otherwise. The text says the state, not the color only.
class LiveBadge extends StatelessWidget {
  /// Whether the livestream sends.
  final bool live;

  /// Initializes the plaque.
  const LiveBadge({super.key, required this.live});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<WkdStatusColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WkdSpace.s2,
        vertical: WkdSpace.s1 / 2,
      ),
      decoration: BoxDecoration(
        color: live ? status.success : null,
        border: live ? null : Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(WkdShape.full),
      ),
      child: Text(
        live
            ? '● ${locales.livestreamLive.toUpperCase()}'
            : locales.livestreamOffline,
        style: theme.textTheme.labelSmall?.copyWith(
          color: live ? status.onSuccess : colors.onSurfaceVariant,
          fontWeight: live ? FontWeight.w700 : null,
        ),
      ),
    );
  }
}

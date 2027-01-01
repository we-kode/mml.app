import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Header of a group of list rows: the [label] at the start with an optional
/// [detail] below and, if [onTap] is set, a filter button at the end, which
/// filters the list by the group.
class ListGroupHeader extends StatelessWidget {
  /// Name of the group.
  final String label;

  /// Second line of the group, e.g. the album below the date.
  final String? detail;

  /// Filters the list by the group.
  final VoidCallback? onTap;

  /// Initializes the header.
  const ListGroupHeader({
    super.key,
    required this.label,
    this.detail,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    Widget line(String text, TextStyle? style) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Align(
      alignment: AlignmentDirectional.bottomStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WkdSpace.s12),
        // the filter icon ends where the metadata of the rows below ends
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            WkdSpace.s4,
            WkdSpace.s4,
            WkdSpace.s4,
            WkdSpace.s1,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: WkdSpace.s1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // the size of the titles of the rows below
                      line(
                        label,
                        theme.listTileTheme.titleTextStyle ??
                            theme.textTheme.bodyLarge,
                      ),
                      if (detail != null)
                        line(
                          detail!,
                          theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                    ],
                  ),
                ),
              ),
              if (onTap != null)
                IconButton(
                  tooltip: AppLocalizations.of(context)!.filterByGroup,
                  color: muted,
                  onPressed: onTap,
                  icon: const Icon(Symbols.filter_list_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

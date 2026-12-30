import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/theme/wkd_size.dart';

/// Row of an [item] in a list: its cover or icon, title with suffix,
/// subtitle and metadata. The [active] item, e.g. the played record, is
/// highlighted. While [selecting], a checkbox shows whether it is [checked].
class ListItemTile extends StatelessWidget {
  /// The shown item.
  final ModelBase item;

  /// Whether the item is highlighted as the active one.
  final bool active;

  /// Whether the list selects items.
  final bool selecting;

  /// Whether the item is selected.
  final bool checked;

  /// Selects or deselects the item.
  final VoidCallback onChecked;

  /// Called on a tap.
  final VoidCallback onTap;

  /// Called on a long press, e.g. to start selecting.
  final VoidCallback? onLongPress;

  /// Initializes the row.
  const ListItemTile({
    super.key,
    required this.item,
    required this.active,
    required this.selecting,
    required this.checked,
    required this.onChecked,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final avatar = item.getAvatar(context);
    final checkbox = Checkbox(
      splashRadius: 0,
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraSmall)),
      ),
      onChanged: (_) => onChecked(),
      value: checked,
    );
    final leading = avatar == null
        ? !selecting
              ? item.getPrefixIcon(context)
              : checkbox
        : Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(WkdShape.extraSmall),
                ),
                child: Container(
                  height: WkdSize.control,
                  width: WkdSize.control,
                  color: scheme.surfaceContainerHighest,
                  child: avatar,
                ),
              ),
              if (selecting)
                Positioned(
                  bottom: -WkdSpace.s4,
                  right: -WkdSpace.s4,
                  child: checkbox,
                ),
            ],
          );

    final subStyle = theme.textTheme.bodyMedium!;
    final titleSuffix = item.getTitleSuffix(context);
    final subtitle = item.getSubtitle(context);
    final metadata = item.getMetadata(context);
    final subMetadata = item.getSubMetadataSpan(context);
    Color color(Color inactive) =>
        active ? scheme.onSecondaryContainer : inactive;
    Widget line(String text, TextStyle? style) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Text(
        text,
        overflow: TextOverflow.fade,
        maxLines: 1,
        softWrap: false,
        style: style,
      ),
    );

    return ListTile(
      selected: active,
      selectedTileColor: scheme.secondaryContainer,
      selectedColor: scheme.onSecondaryContainer,
      leading: leading,
      minVerticalPadding: WkdSpace.s3,
      contentPadding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
      isThreeLine: subtitle != null,
      visualDensity: const VisualDensity(vertical: 0),
      title: Row(
        children: [
          Expanded(child: line(item.getDisplayDescription(), null)),
          if (titleSuffix != null)
            Padding(
              padding: const EdgeInsets.only(left: WkdSpace.s2),
              child: titleSuffix,
            ),
        ],
      ),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: WkdSpace.s1 / 2),
              child: line(
                subtitle,
                subStyle.copyWith(color: color(scheme.onSurfaceVariant)),
              ),
            ),
      trailing: metadata == null && subMetadata == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (metadata != null)
                  Text(
                    metadata,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: color(scheme.onSurface),
                    ),
                  ),
                if (subMetadata != null)
                  Text.rich(
                    subMetadata,
                    style: subStyle.copyWith(
                      color: color(scheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

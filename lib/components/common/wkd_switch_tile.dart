import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/wkd_switch.dart';

/// List tile with a [WkdSwitch] at its end, which a tap on the tile switches
/// too.
class WkdSwitchTile extends StatelessWidget {
  /// Whether the switch is on.
  final bool value;

  /// Called with the new value or null, if the tile is disabled.
  final ValueChanged<bool>? onChanged;

  /// Title of the tile.
  final Widget title;

  /// Text below the [title].
  final Widget? subtitle;

  /// Widget before the [title], e.g. an icon.
  final Widget? secondary;

  /// Padding of the tile.
  final EdgeInsetsGeometry? contentPadding;

  /// Initializes the tile.
  const WkdSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListTile(
        contentPadding: contentPadding,
        leading: secondary,
        title: title,
        subtitle: subtitle,
        enabled: onChanged != null,
        trailing: WkdSwitch(value: value, onChanged: onChanged),
        onTap: onChanged == null ? null : () => onChanged!(!value),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Switch used in all lists and forms, in the size of Material, so it is
/// easy to hit by touch.
class WkdSwitch extends StatelessWidget {
  /// Whether the switch is on.
  final bool value;

  /// Called with the new value or null, if the switch is disabled.
  final ValueChanged<bool>? onChanged;

  /// Initializes the switch.
  const WkdSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(value: value, onChanged: onChanged);
  }
}

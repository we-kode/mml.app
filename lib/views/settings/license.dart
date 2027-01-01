import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// License detail screen.
class LicenseScreen extends StatelessWidget {
  /// License text to show.
  final String license;

  /// Initializes the instance.
  const LicenseScreen({super.key, required this.license});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s4),
        child: Text(license),
      ),
    );
  }
}

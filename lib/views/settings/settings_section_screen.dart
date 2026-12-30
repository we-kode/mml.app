import 'package:material_ui/material_ui.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/extensions/settings/settings_section.dart';
import 'package:mml_app/types/settings/settings_section.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/settings_entries.dart';
import 'package:provider/provider.dart';

/// Page showing the settings of one [section].
class SettingsSectionScreen extends StatelessWidget {
  /// Section whose settings are shown.
  final SettingsSection section;

  /// Initializes the page.
  const SettingsSectionScreen({super.key, required this.section});

  /// Opens the page of the [section] with the settings of the [vm] in the
  /// navigator of the [context], with its name as title and a back button.
  static Future<void> open(
    BuildContext context,
    SettingsViewModel vm,
    SettingsSection section,
  ) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: RouteSettings(
        name: '${SettingsViewModel.route}/${section.name}',
        arguments: NavigationArguments(
          FilterAppBar(
            title: section.label(vm.locales),
            titleOf: section.label,
            enableBack: true,
          ),
        ),
      ),
      builder: (_) => ChangeNotifierProvider<SettingsViewModel>.value(
        value: vm,
        child: SettingsSectionScreen(section: section),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SettingsViewModel>();
    return ListenableBuilder(
      listenable: Listenable.merge([vm, vm.appearance]),
      builder: (context, _) => ListView(
        children: [
          for (final entry in settingsEntries(context, vm, section)) entry.tile,
        ],
      ),
    );
  }
}

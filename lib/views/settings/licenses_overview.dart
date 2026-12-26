import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/view_models/settings/licenses_overview.dart';
import 'package:provider/provider.dart';

/// Overview screen of licenses of all used packages.
class LicensesOverviewScreen extends StatelessWidget {
  /// Initializes the instance.
  const LicensesOverviewScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LicensesOverviewViewModel>(
      create: (context) => LicensesOverviewViewModel(),
      builder: (context, _) {
        var vm = Provider.of<LicensesOverviewViewModel>(context, listen: false);

        return AsyncContent<Map<String, String>>(
          load: () => vm.licenses,
          builder: (context, data) {
            final licenses = data.entries.toList();
            return ListView.builder(
              itemCount: licenses.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  leading: const Icon(Symbols.license),
                  title: Text(licenses[index].key),
                  trailing: const Icon(Symbols.chevron_right),
                  onTap: () => vm.showLicense(
                    licenses[index].key,
                    licenses[index].value,
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

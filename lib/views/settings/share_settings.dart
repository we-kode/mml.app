import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/components/dialogs/share_options_fields.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/view_models/settings/share_settings.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Page of the settings with the options of the share links, the user
/// creates. A change takes effect at once and works without connection to
/// the server.
class ShareSettingsScreen extends StatefulWidget {
  /// Initializes the page.
  const ShareSettingsScreen({super.key});

  @override
  State<ShareSettingsScreen> createState() => _ShareSettingsScreenState();
}

class _ShareSettingsScreenState extends State<ShareSettingsScreen> {
  final ShareSettingsViewModel _vm = ShareSettingsViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AsyncContent<bool>(
      load: _vm.load,
      builder: (context, _) => ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(WkdSpace.s4),
          children: [
            Text(
              locales.shareSettingsInfo,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: WkdSpace.s4),
            ShareOptionsFields(
              options: _vm.options,
              onChanged: (_) => _vm.save(),
            ),
            WkdSwitchTile(
              contentPadding: EdgeInsets.zero,
              title: Text(locales.shareUseAsDefault),
              value: _vm.useDefaults,
              onChanged: _vm.setUseDefaults,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/components/dialogs/share_options_fields.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share_options.dart';
import 'package:mml_app/services/settings_sync.dart';
import 'package:mml_app/services/share.dart';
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
  final ShareService _service = ShareService.getInstance();

  late final Future<(ShareOptions, bool)> _loaded = _load();

  bool? _useDefaults;

  Future<(ShareOptions, bool)> _load() async =>
      (await _service.loadDefaults(), await _service.useDefaults());

  Future<void> _save(ShareOptions options, bool useDefaults) async {
    await _service.saveDefaults(options, useDefaults);
    SettingsSyncService.getInstance().changed();
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AsyncContent<(ShareOptions, bool)>(
      load: () => _loaded,
      builder: (context, data) {
        final (options, saved) = data;
        final useDefaults = _useDefaults ?? saved;
        return ListView(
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
              options: options,
              onChanged: (options) => _save(options, useDefaults),
            ),
            WkdSwitchTile(
              contentPadding: EdgeInsets.zero,
              title: Text(locales.shareUseAsDefault),
              value: useDefaults,
              onChanged: (value) {
                setState(() => _useDefaults = value);
                _save(options, value);
              },
            ),
          ],
        );
      },
    );
  }
}

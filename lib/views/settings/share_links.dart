import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/models/share/share_link_info.dart';
import 'package:mml_app/view_models/settings/share_links.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Page of the settings that lists the active download links of the user and
/// deletes them.
class ShareLinksScreen extends StatefulWidget {
  /// Initializes the page.
  const ShareLinksScreen({super.key});

  @override
  State<ShareLinksScreen> createState() => _ShareLinksScreenState();
}

class _ShareLinksScreenState extends State<ShareLinksScreen> {
  final ShareLinksViewModel _vm = ShareLinksViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _delete(ShareLinkInfo link) async {
    final message = AppLocalizations.of(context)!.shareLinkDeleteInfo;
    if (await showDeleteDialog(context, message: message)) {
      await _vm.delete(link);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final format = DateFormat.yMd().add_Hm();

    return AsyncContent<List<ShareLinkInfo>>(
      load: _vm.load,
      builder: (context, _) => ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final links = _vm.links;
          if (links.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(WkdSpace.s8),
              child: Column(
                children: [
                  Icon(ShareAction.iconData, size: WkdSpace.s12),
                  const SizedBox(height: WkdSpace.s2),
                  Text(
                    locales.shareNoLinks,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            );
          }

          return ListView(
            children: [
              for (final link in links)
                ListTile(
                  title: Text(
                    '${locales.shareLinkRecords(link.recordCount)}'
                    '${link.singleUse ? ' · ${locales.shareSingleUse}' : ''}'
                    '${link.allowListening ? ' · ${locales.shareListening}' : ''}',
                  ),
                  subtitle: Text(
                    '${locales.shareLinkCreatedAt(format.format(link.createdAt.toLocal()))}\n'
                    '${locales.shareLinkExpiresAt(format.format(link.expiresAt.toLocal()))}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Symbols.delete),
                    tooltip: locales.remove,
                    onPressed: () => _delete(link),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

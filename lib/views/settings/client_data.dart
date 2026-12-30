import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/extensions/settings/settings_category.dart';
import 'package:mml_app/models/client/client_data_report.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/view_models/settings/client_data.dart';
import 'package:provider/provider.dart';

/// Screen, which shows a summary of the data the server stores about the
/// client and exports a complete copy.
class ClientDataScreen extends StatelessWidget {
  /// Initializes the instance.
  const ClientDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClientDataViewModel>(
      create: (context) => ClientDataViewModel(),
      builder: (context, _) {
        final vm = Provider.of<ClientDataViewModel>(context, listen: false);
        return FutureBuilder(
          future: vm.init(context),
          builder: (context, snapshot) => Consumer<ClientDataViewModel>(
            builder: (context, vm, _) {
              final report = vm.report;
              if (!snapshot.hasData || vm.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (report == null) {
                return _error(context, vm);
              }

              return _summary(context, vm, report);
            },
          ),
        );
      },
    );
  }

  Widget _error(BuildContext context, ClientDataViewModel vm) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WkdSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.error, size: WkdSpace.s12, color: colors.error),
            const SizedBox(height: WkdSpace.s4),
            Text(
              vm.tooManyRequests
                  ? vm.locales.clientDataTooManyRequests
                  : vm.locales.clientDataNotLoaded,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: WkdSpace.s4),
            if (!vm.tooManyRequests)
              FilledButton.tonal(
                onPressed: vm.load,
                child: Text(vm.locales.reload),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    ClientDataViewModel vm,
    ClientDataReport report,
  ) {
    final locales = vm.locales;
    final date = DateFormat.yMd(Localizations.localeOf(context).toLanguageTag())
        .add_Hm();
    String format(DateTime? value) => value == null ? '-' : date.format(value);

    return ListView(
      children: [
        ListTile(
          title: Text(
            locales.clientDataHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        if (report.incomplete)
          ListTile(
            leading: Icon(
              Symbols.warning,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(locales.clientDataIncomplete),
          ),
        if (report.identity != null) ...[
          _section(context, locales.clientDataRegistration),
          ListTile(
            leading: const Icon(Symbols.person),
            title: Text(report.displayName ?? '-'),
            subtitle: Text(report.deviceIdentifier ?? '-'),
          ),
          ListTile(
            leading: const Icon(Symbols.event),
            title: Text(locales.clientDataRegistered),
            subtitle: Text(format(report.registrationDate)),
          ),
          ListTile(
            leading: const Icon(Symbols.schedule),
            title: Text(locales.clientDataLastActivity),
            subtitle: Text(format(report.lastActivity)),
          ),
          ListTile(
            leading: const Icon(Symbols.group),
            title: Text(locales.clientDataGroups),
            subtitle: Text(
              report.groups.isEmpty
                  ? locales.clientDataNoGroups
                  : report.groups.join(', '),
            ),
          ),
          if (report.consent case final consent?)
            ListTile(
              leading: const Icon(Symbols.verified_user),
              title: Text(locales.clientDataConsent),
              subtitle: Text(
                [
                  format(report.consentDate),
                  if (consent.onlineStatus) locales.showOnlineStatus,
                  if (consent.favoriteBackup) locales.favoriteBackup,
                  if (consent.settingsBackup) locales.settingsBackup,
                  if (consent.statistics) locales.shareStatistics,
                  if (!consent.sharesAny) locales.clientDataConsentNone,
                ].join('\n'),
              ),
            ),
        ],
        if (report.media != null) ...[
          _section(context, locales.clientDataBackups),
          ListTile(
            leading: const Icon(Symbols.star),
            title: Text(locales.clientDataFavorites),
            subtitle: Text(
              locales.clientDataFavoritesCount(
                report.favoriteLists,
                report.favoriteEntries,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Symbols.settings_backup_restore),
            title: Text(locales.clientDataSettings),
            subtitle: Text(
              report.settingsCategories.isEmpty
                  ? '-'
                  : report.settingsCategories
                        .map(
                          (name) =>
                              SettingsCategory.values
                                  .where((c) => c.name == name)
                                  .firstOrNull
                                  ?.label(locales) ??
                              name,
                        )
                        .join(', '),
            ),
          ),
          ListTile(
            leading: const Icon(Symbols.link),
            title: Text(locales.shareMyLinks),
            subtitle: Text('${report.shareLinks}'),
          ),
          ListTile(
            leading: const Icon(Symbols.campaign),
            title: Text(locales.announcements),
            subtitle: Text('${report.notifications}'),
          ),
        ],
        ListTile(
          leading: const Icon(Symbols.info),
          title: Text(locales.clientDataStatistics),
        ),
        Padding(
          padding: const EdgeInsets.all(WkdSpace.s4),
          child: FilledButton.tonalIcon(
            onPressed: () => vm.export(context),
            icon: Icon(ShareAction.iconData),
            label: Text(locales.clientDataExport),
          ),
        ),
      ],
    );
  }

  Widget _section(BuildContext context, String title) => ListTile(
    dense: true,
    visualDensity: const VisualDensity(vertical: -4),
    title: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/privacy_policy_link.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/components/intro/setup_step.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/client/privacy_choices.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:provider/provider.dart';

/// Privacy consent: the user agrees to everything the app shares beyond the
/// data needed to work or chooses single options.
class PrivacyConsentScreen extends StatelessWidget {
  /// Creates the view model of the screen.
  final PrivacyConsentViewModel Function()? createViewModel;

  /// Initializes the instance. [createViewModel] can be replaced in tests.
  const PrivacyConsentScreen({super.key, this.createViewModel});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PrivacyConsentViewModel>(
      create: (_) => createViewModel?.call() ?? PrivacyConsentViewModel(),
      child: Consumer<PrivacyConsentViewModel>(
        builder: (context, vm, _) {
          final locales = AppLocalizations.of(context)!;
          return PopScope(
            canPop: !vm.customizing,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                vm.customize(false);
              }
            },
            child: Scaffold(
              appBar: vm.customizing
                  ? AppBar(
                      leading: BackButton(onPressed: () => vm.customize(false)),
                    )
                  : null,
              body: SetupStep(
                key: ValueKey(vm.customizing),
                title: vm.customizing
                    ? locales.settingsSectionPrivacy
                    : locales.consentTitle,
                hint: vm.customizing
                    ? locales.consentCustomizeHint
                    : locales.consentHint,
                builder: (context, _) => Column(
                  children: [
                    if (!vm.customizing)
                      ListTile(
                        leading: const Icon(Symbols.person),
                        title: Text(locales.consentRequired),
                        subtitle: Text(locales.consentRequiredHint),
                      ),
                    ..._options(vm, locales),
                    const PrivacyPolicyLink(),
                  ],
                ),
              ),
              bottomNavigationBar: _buttons(vm, locales),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _options(PrivacyConsentViewModel vm, AppLocalizations locales) {
    final choices = vm.choices;
    Widget option(
      IconData icon,
      String title,
      String hint,
      bool value,
      PrivacyChoices Function(bool value) change,
    ) => vm.customizing
        ? WkdSwitchTile(
            secondary: Icon(icon),
            title: Text(title),
            subtitle: Text(hint),
            value: value,
            onChanged: (value) => vm.choose(change(value)),
          )
        : ListTile(
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(hint),
          );

    return [
      option(
        Symbols.wifi_tethering,
        locales.showOnlineStatus,
        locales.showOnlineStatusHint,
        choices.onlineStatus,
        (value) => choices.copyWith(onlineStatus: value),
      ),
      option(
        Symbols.bookmark_star,
        locales.favoriteBackup,
        locales.favoriteBackupHint,
        choices.favoriteBackup,
        (value) => choices.copyWith(favoriteBackup: value),
      ),
      option(
        Symbols.settings_backup_restore,
        locales.settingsBackup,
        locales.settingsBackupHint,
        choices.settingsBackup,
        (value) => choices.copyWith(settingsBackup: value),
      ),
      option(
        Symbols.bar_chart,
        locales.shareStatistics,
        locales.shareStatisticsHint,
        choices.statistics,
        (value) => choices.copyWith(statistics: value),
      ),
    ];
  }

  Widget _buttons(
    PrivacyConsentViewModel vm,
    AppLocalizations locales,
  ) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(WkdSpace.s4),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SetupStep.contentWidth),
          // the buttons move below each other, if they do not fit into a row
          child: SizedBox(
            width: double.infinity,
            child: vm.customizing
                ? FilledButton(
                    onPressed: vm.done,
                    child: Text(locales.consentDone),
                  )
                : OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    overflowDirection: VerticalDirection.up,
                    spacing: WkdSpace.s2,
                    overflowSpacing: WkdSpace.s2,
                    children: [
                      TextButton(
                        onPressed: () => vm.customize(true),
                        child: Text(locales.consentCustomize),
                      ),
                      FilledButton(
                        onPressed: vm.agree,
                        child: Text(locales.consentAgree),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/vertical_spacer.dart';
import 'package:mml_app/extensions/app_language.dart';
import 'package:mml_app/extensions/color_palette.dart';
import 'package:mml_app/extensions/settings_category.dart';
import 'package:mml_app/extensions/theme_mode.dart';
import 'package:mml_app/models/app_language.dart';
import 'package:mml_app/models/color_palette.dart';
import 'package:mml_app/types/settings_category.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/view_models/settings.dart';
import 'package:provider/provider.dart';

/// Settings screen.
class SettingsScreen extends StatelessWidget {
  /// Initializes the instance.
  const SettingsScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SettingsViewModel>(
      create: (context) => SettingsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<SettingsViewModel>(context, listen: false);

        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              children: [
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.privacySection,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.wifi_tethering),
                  title: Text(vm.locales.showOnlineStatus),
                  subtitle: Text(
                    vm.locales.showOnlineStatusHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: vm.updateShowOnlineStatus,
                        value: vm.showOnlineStatus,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.bookmark_star),
                  title: Text(vm.locales.favoriteBackup),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: vm.updateFavoriteBackup,
                        value: vm.favoriteBackup,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.settings_backup_restore),
                  title: Text(vm.locales.settingsBackup),
                  subtitle: Text(
                    vm.locales.settingsBackupHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: vm.updateSettingsBackup,
                        value: vm.settingsBackup,
                      );
                    },
                  ),
                ),
                Consumer<SettingsViewModel>(
                  builder: (context, vm, _) {
                    return Column(
                      children: [
                        for (final category in SettingsCategory.values)
                          ListTile(
                            key: ValueKey(category),
                            enabled: vm.settingsBackup,
                            contentPadding: const EdgeInsetsDirectional.only(
                              start: 56,
                              end: 24,
                            ),
                            title: Text(category.label(vm.locales)),
                            trailing: Switch(
                              onChanged: vm.settingsBackup
                                  ? (value) =>
                                        vm.updateBackupCategory(category, value)
                                  : null,
                              value: vm.backupCategories.contains(category),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (vm.privacyLink.isNotEmpty)
                  ListTile(
                    leading: const Icon(Symbols.verified_user),
                    title: Text(vm.locales.privacyPolicy),
                    onTap: vm.showPrivacyPolicy,
                  ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.display,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.contrast),
                  title: Text(vm.locales.themeMode),
                  trailing: SizedBox(
                    width: SettingsViewModel.dropdownWidth,
                    child: ListenableBuilder(
                      listenable: vm.appearance,
                      builder: (context, _) => SegmentedButton<ThemeMode>(
                        style: SettingsViewModel.modeButtonStyle,
                        showSelectedIcon: false,
                        segments: [
                          for (final mode in ThemeMode.values)
                            ButtonSegment(
                              value: mode,
                              icon: Icon(mode.icon),
                              tooltip: mode.label(vm.locales),
                            ),
                        ],
                        selected: {vm.appearance.themeMode},
                        onSelectionChanged: (modes) =>
                            vm.appearance.setThemeMode(modes.single),
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.palette),
                  title: Text(vm.locales.colors),
                  trailing: DropdownMenu<ColorPalette>(
                    width: SettingsViewModel.dropdownWidth,
                    inputDecorationTheme: SettingsViewModel.dropdownDecoration,
                    selectOnly: true,
                    leadingIcon: vm.palette.icon(Theme.of(context).brightness),
                    dropdownMenuEntries: [
                      for (final palette in vm.palettes)
                        DropdownMenuEntry(
                          value: palette,
                          label: palette.label(vm.locales),
                          leadingIcon: palette.icon(
                            Theme.of(context).brightness,
                          ),
                        ),
                    ],
                    initialSelection: vm.palette,
                    onSelected: (palette) => vm.appearance.setPalette(palette!),
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.language),
                  title: Text(vm.locales.language),
                  trailing: DropdownMenu<AppLanguage>(
                    width: SettingsViewModel.dropdownWidth,
                    inputDecorationTheme: SettingsViewModel.dropdownDecoration,
                    selectOnly: true,
                    dropdownMenuEntries: [
                      for (final language in AppLanguage.values)
                        DropdownMenuEntry(
                          value: language,
                          label: language.label(vm.locales),
                        ),
                    ],
                    initialSelection: vm.appearance.language,
                    onSelected: (language) =>
                        vm.appearance.setLanguage(language!),
                  ),
                ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.records,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(vm.locales.displayDescription),
                ),
                ListTile(
                  leading: const Icon(Symbols.numbers),
                  title: Text(vm.locales.showTrackNumber),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: (value) => {
                          vm.recordViewSettings.tracknumber = value,
                          vm.updateRecordViewSettings(),
                        },
                        value: vm.recordViewSettings.tracknumber,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.genres),
                  title: Text(vm.locales.showGenre),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: (value) => {
                          vm.recordViewSettings.genre = value,
                          vm.updateRecordViewSettings(),
                        },
                        value: vm.recordViewSettings.genre,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.translate),
                  title: Text(vm.locales.showLanguage),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: (value) => {
                          vm.recordViewSettings.language = value,
                          vm.updateRecordViewSettings(),
                        },
                        value: vm.recordViewSettings.language,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.image),
                  title: Text(vm.locales.cover),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: (value) => {
                          vm.recordViewSettings.cover = value,
                          vm.updateRecordViewSettings(),
                        },
                        value: vm.recordViewSettings.cover,
                      );
                    },
                  ),
                ),
                Consumer<SettingsViewModel>(
                  builder: (context, vm, _) => vm.groups.length < 2
                      ? const SizedBox.shrink()
                      : ListTile(
                          leading: const Icon(Symbols.vibration),
                          title: Text(vm.locales.groups),
                          subtitle: Text(
                            vm.hiddenGroups.isEmpty
                                ? vm.locales.hiddenGroupsNone
                                : vm.locales.hiddenGroupsCount(
                                    vm.hiddenGroups.length,
                                  ),
                          ),
                          trailing: const Icon(Symbols.chevron_right),
                          onTap: vm.showHiddenGroups,
                        ),
                ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.settings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.filter_alt),
                  title: Text(vm.locales.saveFilters),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: (value) => {
                          vm.saveFilters = value,
                          vm.updateFilterSaveSettings(),
                        },
                        value: vm.saveFilters,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.play_circle),
                  title: Text(vm.locales.resumePlayback),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: vm.updateResumePlayback,
                        value: vm.resumePlayback,
                      );
                    },
                  ),
                ),
                Consumer<SettingsViewModel>(
                  builder: (context, vm, _) {
                    return Column(
                      children: [
                        if (vm.shareLinksAvailable)
                          ListTile(
                            leading: Icon(ShareAction.iconData),
                            title: Text(vm.locales.shareMyLinks),
                            onTap: vm.showShareLinks,
                          ),
                        if (vm.shareOptionsAvailable)
                          ListTile(
                            leading: const Icon(Symbols.link),
                            title: Text(vm.locales.shareSettings),
                            onTap: vm.showShareSettings,
                            trailing: IconButton(
                              icon: const Icon(Symbols.info),
                              tooltip: vm.locales.info,
                              onPressed: vm.showShareSettingsInfo,
                            ),
                          ),
                      ],
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Symbols.qr_code_2),
                  title: Text(vm.locales.changeServerConnection),
                  onTap: vm.changeServerConnection,
                ),
                ListTile(
                  leading: Icon(
                    Symbols.app_blocking,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    vm.locales.removeRegistration,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: vm.removeRegistration,
                ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.announcements,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.campaign),
                  title: Text(vm.locales.showAnnouncementBanner),
                  trailing: Consumer<SettingsViewModel>(
                    builder: (context, vm, _) {
                      return Switch(
                        onChanged: vm.updateShowAnnouncementBanner,
                        value: vm.showAnnouncementBanner,
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.notifications),
                  title: Text(vm.locales.showAnnouncements),
                  onTap: vm.showAnnouncements,
                ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.cacheSettings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.avg_pace),
                  trailing: DropdownMenu(
                    width: SettingsViewModel.dropdownWidth,
                    inputDecorationTheme: SettingsViewModel.dropdownDecoration,
                    selectOnly: true,
                    dropdownMenuEntries: [
                      DropdownMenuEntry(
                        value: 7,
                        label: vm.locales.cacheRangeWeek,
                      ),
                      DropdownMenuEntry(
                        value: 30,
                        label: vm.locales.cacheRangeMonth,
                      ),
                      DropdownMenuEntry(
                        value: 365,
                        label: vm.locales.cacheRangeYear,
                      ),
                      DropdownMenuEntry(
                        value: 3650,
                        label: vm.locales.cacheRangeNever,
                      ),
                    ],
                    initialSelection: vm.cacheManager.durationLimit,
                    onSelected: (value) {
                      vm.updateCacheLimits(duration: value);
                    },
                  ),
                  title: Text(vm.locales.cacheRemoveTime),
                ),
                verticalSpacer,
                TextButton(
                  onPressed: () {
                    vm.clearCache();
                  },
                  child: ValueListenableBuilder<double>(
                    valueListenable: vm.cacheManager.cacheSizeMB,
                    builder: (context, size, _) {
                      return Text(
                        '${vm.locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
                      );
                    },
                  ),
                ),
                const Divider(),
                verticalSpacer,
                ListTile(
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -4),
                  title: Text(
                    vm.locales.info,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.help),
                  title: Text(vm.locales.faq),
                  onTap: vm.showFAQ,
                ),
                if (vm.supportEMail.isNotEmpty)
                  ListTile(
                    leading: const Icon(Symbols.feedback),
                    title: Text(vm.locales.sendFeedback),
                    onTap: vm.sendFeedback,
                  ),
                if (vm.legalInfoLink.isNotEmpty)
                  ListTile(
                    leading: const Icon(Symbols.privacy_tip),
                    title: Text(vm.locales.legalInformation),
                    onTap: vm.showLegalInformation,
                  ),
                ListTile(
                  leading: const Icon(Symbols.database),
                  title: Text(vm.locales.clientData),
                  onTap: vm.showClientData,
                ),
                ListTile(
                  leading: const Icon(Symbols.key),
                  title: Text(vm.locales.licenses),
                  onTap: vm.showLicensesOverview,
                ),
                ListTile(
                  leading: const Icon(Symbols.new_releases),
                  title: Text(vm.version),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/extensions/settings/app_language.dart';
import 'package:mml_app/extensions/settings/color_palette.dart';
import 'package:mml_app/extensions/records/record_grouping.dart';
import 'package:mml_app/extensions/settings/settings_category.dart';
import 'package:mml_app/extensions/settings/theme_mode.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/types/settings/settings_section.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/hidden_groups.dart';
import 'package:mml_app/views/settings/settings_dialogs.dart';
import 'package:mml_app/components/common/wkd_switch_tile.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Returns the settings of the [section] with the values of the [vm]. A
/// section without settings, e.g. sharing without share links, is empty.
List<SettingsEntry> settingsEntries(
  BuildContext context,
  SettingsViewModel vm,
  SettingsSection section,
) {
  final locales = vm.locales;
  final theme = Theme.of(context);
  SettingsEntry toggle(
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool>? onChanged, {
    String? hint,
  }) => SettingsEntry(
    title,
    subtitle: hint,
    WkdSwitchTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: hint == null ? null : Text(hint),
      value: value,
      onChanged: onChanged,
    ),
  );
  // a tonal button over the whole row; a dangerous one in the error colors
  Widget button(
    IconData icon,
    String label,
    VoidCallback onPressed, {
    bool danger = false,
  }) => Padding(
    padding: const EdgeInsets.all(WkdSpace.s4),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton.tonalIcon(
        style: danger
            ? FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
              )
            : null,
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    ),
  );
  SettingsEntry action(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Widget? trailing,
    String? hint,
  }) => SettingsEntry(
    title,
    subtitle: hint,
    ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: hint == null ? null : Text(hint),
      trailing: trailing,
      onTap: onTap,
    ),
  );
  SettingsEntry choice<T>(
    IconData icon,
    String title,
    T selected,
    List<(T, String)> options,
    ValueChanged<T> onSelected, {
    Widget? leading,
    String? hint,
  }) {
    final tile = ListTile(
      minTileHeight: SettingsViewModel.controlRowHeight,
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownMenu<T>(
        key: ValueKey(locales.localeName),
        width: SettingsViewModel.dropdownWidth,
        inputDecorationTheme: SettingsViewModel.dropdownDecoration(theme),
        selectOnly: true,
        leadingIcon: leading,
        dropdownMenuEntries: [
          for (final (value, label) in options)
            DropdownMenuEntry(value: value, label: label),
        ],
        initialSelection: selected,
        onSelected: (value) => onSelected(value as T),
      ),
    );
    return SettingsEntry(
      title,
      subtitle: hint,
      // the dropdown leaves too little width for a hint next to it
      hint == null
          ? tile
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tile,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
                  child: Text(
                    hint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  return switch (section) {
    SettingsSection.appearance => [
      SettingsEntry(
        locales.themeMode,
        ListTile(
          minTileHeight: SettingsViewModel.controlRowHeight,
          leading: const Icon(Symbols.contrast),
          title: Text(locales.themeMode),
          trailing: SizedBox(
            width: SettingsViewModel.dropdownWidth,
            child: SegmentedButton<ThemeMode>(
              style: SettingsViewModel.modeButtonStyle,
              showSelectedIcon: false,
              segments: [
                for (final mode in ThemeMode.values)
                  ButtonSegment(
                    value: mode,
                    icon: Icon(mode.icon),
                    tooltip: mode.label(locales),
                  ),
              ],
              selected: {vm.appearance.themeMode},
              onSelectionChanged: (modes) =>
                  vm.appearance.setThemeMode(modes.single),
            ),
          ),
        ),
      ),
      choice<ColorPalette>(
        Symbols.palette,
        locales.colors,
        vm.palette,
        [for (final p in vm.palettes) (p, p.label(locales))],
        vm.appearance.setPalette,
        leading: vm.palette.icon(theme.brightness),
      ),
      choice<AppLanguage>(
        Symbols.language,
        locales.language,
        vm.appearance.language,
        [for (final l in AppLanguage.values) (l, l.label(locales))],
        vm.appearance.setLanguage,
      ),
    ],
    SettingsSection.records => [
      choice<RecordGrouping>(
        Symbols.format_list_bulleted,
        locales.grouping,
        vm.grouping,
        [for (final g in RecordGrouping.values) (g, g.label(locales))],
        vm.updateGrouping,
      ),
      if (vm.grouping == RecordGrouping.dateAndAlbum)
        toggle(
          Symbols.swap_vert,
          locales.groupAlbumFirst,
          vm.groupAlbumFirst,
          vm.updateGroupAlbumFirst,
        ),
      toggle(
        Symbols.numbers,
        locales.showTrackNumber,
        vm.recordViewSettings.tracknumber,
        (value) {
          vm.recordViewSettings.tracknumber = value;
          vm.updateRecordViewSettings();
        },
      ),
      toggle(Symbols.genres, locales.showGenre, vm.recordViewSettings.genre, (
        value,
      ) {
        vm.recordViewSettings.genre = value;
        vm.updateRecordViewSettings();
      }),
      toggle(
        Symbols.translate,
        locales.showLanguage,
        vm.recordViewSettings.language,
        (value) {
          vm.recordViewSettings.language = value;
          vm.updateRecordViewSettings();
        },
      ),
      toggle(Symbols.image, locales.cover, vm.recordViewSettings.cover, (
        value,
      ) {
        vm.recordViewSettings.cover = value;
        vm.updateRecordViewSettings();
      }),
      toggle(Symbols.filter_alt, locales.saveFilters, vm.saveFilters, (value) {
        vm.saveFilters = value;
        vm.updateFilterSaveSettings();
      }),
      if (vm.groups.length >= 2)
        SettingsEntry(
          locales.groups,
          ListTile(
            leading: const Icon(Symbols.vibration),
            title: Text(locales.groups),
            subtitle: Text(
              vm.hiddenGroups.isEmpty
                  ? locales.hiddenGroupsNone
                  : locales.hiddenGroupsCount(vm.hiddenGroups.length),
            ),
            trailing: const Icon(Symbols.chevron_right),
            onTap: () => HiddenGroupsScreen.open(context, vm),
          ),
        ),
    ],
    SettingsSection.playback => [
      toggle(
        Symbols.play_circle,
        locales.resumePlayback,
        vm.resumePlayback,
        vm.updateResumePlayback,
        hint: locales.resumePlaybackHint,
      ),
      toggle(
        Symbols.picture_in_picture_alt,
        locales.miniPlayerStart,
        vm.miniPlayerStart,
        vm.updateMiniPlayerStart,
        hint: locales.miniPlayerStartHint,
      ),
      toggle(
        Symbols.linear_scale,
        locales.plainSeekBar,
        vm.plainSeekBar,
        vm.updatePlainSeekBar,
        hint: locales.plainSeekBarHint,
      ),
    ],
    SettingsSection.sharing => [
      if (vm.shareOptionsAvailable)
        action(
          ShareAction.iconData,
          locales.shareSettings,
          vm.showShareSettings,
          hint: locales.shareSettingsHint,
          trailing: const Icon(Symbols.chevron_right),
        ),
      if (vm.shareLinksAvailable)
        action(
          Symbols.link,
          locales.shareMyLinks,
          vm.showShareLinks,
          hint: locales.shareMyLinksInfo,
          trailing: const Icon(Symbols.chevron_right),
        ),
    ],
    SettingsSection.announcements => [
      toggle(
        Symbols.campaign,
        locales.showAnnouncementBanner,
        vm.showAnnouncementBanner,
        vm.updateShowAnnouncementBanner,
      ),
      action(
        Symbols.notifications,
        locales.showAnnouncements,
        () => SettingsDialogs.announcements(context, vm),
      ),
    ],
    SettingsSection.privacy => [
      toggle(
        Symbols.wifi_tethering,
        locales.showOnlineStatus,
        vm.showOnlineStatus,
        vm.updateShowOnlineStatus,
        hint: locales.showOnlineStatusHint,
      ),
      toggle(
        Symbols.bar_chart,
        locales.shareStatistics,
        vm.shareStatistics,
        vm.updateShareStatistics,
        hint: locales.shareStatisticsHint,
      ),
      toggle(
        Symbols.bookmark_star,
        locales.favoriteBackup,
        vm.favoriteBackup,
        vm.updateFavoriteBackup,
        hint: locales.favoriteBackupHint,
      ),
      toggle(
        Symbols.settings_backup_restore,
        locales.settingsBackup,
        vm.settingsBackup,
        vm.updateSettingsBackup,
        hint: locales.settingsBackupHint,
      ),
      for (final category in SettingsCategory.values)
        SettingsEntry(
          category.label(locales),
          WkdSwitchTile(
            key: ValueKey(category),
            contentPadding: const EdgeInsetsDirectional.only(
              start: SettingsViewModel.nestedIndent,
              end: WkdSpace.s4,
            ),
            title: Text(category.label(locales)),
            value: vm.backupCategories.contains(category),
            onChanged: vm.settingsBackup
                ? (value) => vm.updateBackupCategory(category, value)
                : null,
          ),
        ),
      action(
        Symbols.database,
        locales.clientData,
        vm.showClientData,
        hint: locales.clientDataInfo,
        trailing: const Icon(Symbols.chevron_right),
      ),
      if (AppConfig.privacyUrl.isNotEmpty)
        action(
          Symbols.verified_user,
          locales.privacyPolicy,
          vm.showPrivacyPolicy,
          trailing: const Icon(Symbols.open_in_new),
        ),
    ],
    SettingsSection.storage => [
      choice<int>(
        Symbols.avg_pace,
        locales.cacheRemoveTime,
        vm.cacheManager.durationLimit,
        [
          (7, locales.cacheRangeWeek),
          (30, locales.cacheRangeMonth),
          (365, locales.cacheRangeYear),
          (3650, locales.cacheRangeNever),
        ],
        (value) => vm.updateCacheLimits(duration: value),
        hint: locales.cacheRemoveTimeInfo,
      ),
      SettingsEntry(
        locales.cacheRemove,
        ValueListenableBuilder<double>(
          valueListenable: vm.cacheManager.cacheSizeMB,
          builder: (context, size, _) => button(
            Symbols.delete_sweep,
            '${locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
            () => SettingsDialogs.clearCache(context, vm),
          ),
        ),
      ),
    ],
    SettingsSection.connection => [
      action(
        Symbols.qr_code_2,
        locales.changeServerConnection,
        vm.changeServerConnection,
        trailing: const Icon(Symbols.chevron_right),
      ),
      SettingsEntry(
        locales.removeRegistration,
        button(
          Symbols.app_blocking,
          locales.removeRegistration,
          () => SettingsDialogs.removeRegistration(context, vm),
          danger: true,
        ),
      ),
    ],
    SettingsSection.info => [
      action(
        Symbols.help,
        locales.faq,
        vm.showFAQ,
        trailing: const Icon(Symbols.chevron_right),
      ),
      if (AppConfig.supportEMail.isNotEmpty)
        action(Symbols.feedback, locales.sendFeedback, vm.sendFeedback),
      if (AppConfig.legalInfoUrl.isNotEmpty)
        action(
          Symbols.privacy_tip,
          locales.legalInformation,
          vm.showLegalInformation,
          trailing: const Icon(Symbols.open_in_new),
        ),
      action(
        Symbols.license,
        locales.licenses,
        vm.showLicensesOverview,
        trailing: const Icon(Symbols.chevron_right),
      ),
      SettingsEntry(
        vm.version,
        ListTile(
          leading: const Icon(Symbols.new_releases),
          title: Text(vm.version),
        ),
      ),
    ],
  };
}

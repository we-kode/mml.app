import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/extensions/records/record_grouping.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/hidden_groups.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Display, grouping and filters of the records list.
List<SettingsEntry> recordsEntries(BuildContext context, SettingsViewModel vm) {
  final locales = vm.locales;
  final settings = vm.records;
  return [
    choiceEntry<RecordGrouping>(
      Symbols.format_list_bulleted,
      locales.grouping,
      settings.grouping,
      [for (final g in RecordGrouping.values) (g, g.label(locales))],
      settings.updateGrouping,
    ),
    if (settings.grouping == RecordGrouping.dateAndAlbum)
      toggleEntry(
        Symbols.swap_vert,
        locales.groupAlbumFirst,
        settings.groupAlbumFirst,
        settings.updateGroupAlbumFirst,
      ),
    toggleEntry(
      Symbols.numbers,
      locales.showTrackNumber,
      settings.details.tracknumber,
      (value) =>
          settings.updateDetails((details) => details.tracknumber = value),
    ),
    toggleEntry(
      Symbols.genres,
      locales.showGenre,
      settings.details.genre,
      (value) => settings.updateDetails((details) => details.genre = value),
    ),
    toggleEntry(
      Symbols.translate,
      locales.showLanguage,
      settings.details.language,
      (value) => settings.updateDetails((details) => details.language = value),
    ),
    toggleEntry(
      Symbols.image,
      locales.cover,
      settings.details.cover,
      (value) => settings.updateDetails((details) => details.cover = value),
    ),
    toggleEntry(
      Symbols.filter_alt,
      locales.saveFilters,
      settings.saveFilters,
      settings.updateSaveFilters,
    ),
    if (settings.groups.length >= 2)
      SettingsEntry(
        locales.groups,
        ListTile(
          leading: const Icon(Symbols.vibration),
          title: Text(locales.groups),
          subtitle: Text(
            settings.hiddenGroups.isEmpty
                ? locales.hiddenGroupsNone
                : locales.hiddenGroupsCount(settings.hiddenGroups.length),
          ),
          trailing: const Icon(Symbols.chevron_right),
          onTap: () => HiddenGroupsScreen.open(context, settings),
        ),
      ),
  ];
}

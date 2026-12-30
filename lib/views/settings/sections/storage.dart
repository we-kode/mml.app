import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/settings_dialogs.dart';
import 'package:mml_app/components/settings/settings_button.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Cache of the covers.
List<SettingsEntry> storageEntries(BuildContext context, SettingsViewModel vm) {
  final locales = vm.locales;
  return [
    choiceEntry<int>(
      Symbols.avg_pace,
      locales.cacheRemoveTime,
      vm.cache.days,
      [
        (7, locales.cacheRangeWeek),
        (30, locales.cacheRangeMonth),
        (365, locales.cacheRangeYear),
        (3650, locales.cacheRangeNever),
      ],
      vm.cache.updateDays,
      hint: locales.cacheRemoveTimeInfo,
    ),
    SettingsEntry(
      locales.cacheRemove,
      ValueListenableBuilder<double>(
        valueListenable: vm.cache.size,
        builder: (context, size, _) => SettingsButton(
          icon: Symbols.delete_sweep,
          label: '${locales.cacheRemove} (${size.toStringAsFixed(2)} MB)',
          onPressed: () => SettingsDialogs.clearCache(context, vm),
        ),
      ),
    ),
  ];
}

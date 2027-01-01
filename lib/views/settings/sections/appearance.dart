import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/extensions/settings/app_language.dart';
import 'package:mml_app/extensions/settings/color_palette.dart';
import 'package:mml_app/extensions/settings/theme_mode.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/components/settings/settings_style.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Theme, colors and language.
List<SettingsEntry> appearanceEntries(
  BuildContext context,
  SettingsViewModel vm,
) {
  final locales = vm.locales;
  final theme = Theme.of(context);
  return [
    SettingsEntry(
      locales.themeMode,
      ListTile(
        minTileHeight: SettingsStyle.controlRowHeight,
        leading: const Icon(Symbols.contrast),
        title: Text(locales.themeMode),
        trailing: SizedBox(
          width: SettingsStyle.dropdownWidth,
          child: SegmentedButton<ThemeMode>(
            style: SettingsStyle.modeButtonStyle,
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
    choiceEntry<ColorPalette>(
      Symbols.palette,
      locales.colors,
      vm.palette,
      [for (final p in vm.palettes) (p, p.label(locales))],
      vm.appearance.setPalette,
      leading: vm.palette.icon(theme.brightness),
    ),
    choiceEntry<AppLanguage>(
      Symbols.language,
      locales.language,
      vm.appearance.language,
      [for (final l in AppLanguage.values) (l, l.label(locales))],
      vm.appearance.setLanguage,
    ),
  ];
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_size.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Sizes and styles shared by the rows of the settings.
abstract final class SettingsStyle {
  /// Width of the dropdowns of the settings.
  static const double dropdownWidth = WkdSize.dropdown;

  /// Start of the rows nested below a switch, aligned with its title: the
  /// padding of the tile, its icon and the gap to the title.
  static const double nestedIndent = WkdSpace.s4 + WkdSpace.s6 + WkdSpace.s3;

  /// Height of the dropdowns and buttons of the settings, lower than the
  /// text fields, so the rows stay calm.
  static const double controlHeight = WkdSpace.s12;

  /// Decoration of the dropdowns of the settings: the one of the theme,
  /// but [controlHeight] high.
  static InputDecorationThemeData dropdownDecoration(ThemeData theme) =>
      theme.dropdownMenuTheme.inputDecorationTheme!.copyWith(
        contentPadding: const EdgeInsets.fromLTRB(
          WkdSpace.s3,
          WkdSpace.s3,
          0,
          WkdSpace.s3,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: controlHeight,
          minHeight: controlHeight,
        ),
        suffixIconConstraints: const BoxConstraints.tightFor(
          width: controlHeight,
          height: controlHeight,
        ),
      );

  /// Height of the rows with a dropdown or the mode buttons, so they keep a
  /// gap between each other.
  static const double controlRowHeight = controlHeight + WkdSpace.s4;

  /// Icon and font size of the mode buttons, from which their height is
  /// computed.
  static const double _modeButtonFontSize = WkdSpace.s4 * 1.25;

  /// Style of the mode buttons, which are [controlHeight] high on all
  /// platforms.
  static const ButtonStyle modeButtonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: _modeButtonFontSize)),
    iconSize: WidgetStatePropertyAll(_modeButtonFontSize),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: 12,
        vertical: (controlHeight - _modeButtonFontSize) / 2,
      ),
    ),
  );
}

import 'package:mml_app/theme/wkd_space.dart';

/// Recurring sizes of the WeKoDe design system in logical pixels, so the same
/// element has the same size everywhere.
abstract final class WkdSize {
  /// 1.25rem: small icon, e.g. in a status line or a chip.
  static const iconSmall = WkdSpace.s4 * 1.25;

  /// 2.5rem: visible size of an icon button, an avatar or a small control.
  static const control = WkdSpace.s4 * 2.5;

  /// 12.5rem: width of a dropdown menu next to a setting.
  static const dropdown = WkdSpace.s4 * 12.5;

  /// 31.25rem: width of the content of a dialog with longer text.
  static const dialog = WkdSpace.s4 * 31.25;

  /// 35rem: largest width of a dialog, a side pane or a side sheet.
  static const pane = WkdSpace.s4 * 35;
}

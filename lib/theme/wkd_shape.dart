/// Corner radius tokens of the WeKoDe design system in logical pixels
/// (`wkd-sys-shape-corner-*`, 1rem = 16 dp).
abstract final class WkdShape {
  /// 0.25rem: text fields, snackbars, badges.
  static const extraSmall = 4.0;

  /// 0.5rem: chips, menus, tooltips.
  static const small = 8.0;

  /// 0.75rem: cards and the pressed state of buttons.
  static const medium = 12.0;

  /// 1rem: FAB, navigation drawer, large cards.
  static const large = 16.0;

  /// 1.25rem: highlighted cards.
  static const largeIncreased = 20.0;

  /// 1.75rem: dialogs and sheets.
  static const extraLarge = 28.0;

  /// 2rem: hero containers.
  static const extraLargeIncreased = 32.0;

  /// 3rem: very large surfaces.
  static const extraExtraLarge = 48.0;

  /// Pill: buttons at rest, chips, switches.
  static const full = 9999.0;
}

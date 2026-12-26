/// Window width breakpoints of the WeKoDe design system in logical pixels
/// (`wkd-bp-*`, 1em = 16 dp).
abstract final class WkdBreakpoint {
  /// 37.5em: navigation rail instead of bottom bar.
  static const medium = 600.0;

  /// 52.5em: two pane layouts such as side sheets.
  static const expanded = 840.0;

  /// 75em: permanently visible navigation drawer.
  static const large = 1200.0;

  /// 100em: limit the content width.
  static const extraLarge = 1600.0;
}

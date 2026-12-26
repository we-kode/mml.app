/// Opacities of the states of the WeKoDe design system (`wkd-sys-state-*`
/// and `wkd-scrim-opacity`), with which a content color is laid over an
/// element.
abstract final class WkdState {
  /// Hover (8 %), also for light fills, e.g. the area below a chart line.
  static const hover = 0.08;

  /// Keyboard focus (10 %).
  static const focus = 0.1;

  /// Pressed (10 %).
  static const pressed = 0.1;

  /// Dragged (16 %).
  static const dragged = 0.16;

  /// Disabled content (38 %).
  static const disabledContent = 0.38;

  /// Disabled container (12 %).
  static const disabledContainer = 0.12;

  /// Scrim behind modals (32 %).
  static const scrim = 0.32;
}

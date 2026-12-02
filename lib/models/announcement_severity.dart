import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Severities of an announcement.
abstract class AnnouncementSeverity {
  /// General information.
  static const int info = 1;

  /// Announcement of a maintenance.
  static const int maintenance = 2;

  /// Important message.
  static const int important = 3;

  /// Returns the icon of the [severity].
  static IconData icon(int severity) {
    return switch (severity) {
      maintenance => Symbols.construction,
      important => Symbols.priority_high,
      _ => Symbols.info,
    };
  }

  /// Returns the background color of the [severity] and the color of the
  /// content on it, so the severities can be told apart at a glance.
  static (Color, Color) colors(int severity, ColorScheme scheme) {
    return switch (severity) {
      maintenance => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      important => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.primaryContainer, scheme.onPrimaryContainer),
    };
  }
}

import 'package:material_ui/material_ui.dart';

/// One setting of the settings screen with the texts the search finds it by.
class SettingsEntry {
  /// Title of the setting.
  final String title;

  /// Further text of the setting found by the search, e.g. its hint.
  final String? subtitle;

  /// Row showing and changing the setting.
  final Widget tile;

  /// Initializes the entry.
  const SettingsEntry(this.title, this.tile, {this.subtitle});

  /// Whether the setting contains the lower case [query].
  bool matches(String query) =>
      title.toLowerCase().contains(query) ||
      (subtitle?.toLowerCase().contains(query) ?? false);
}

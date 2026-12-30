/// Groups of personal settings, which the user can back up on the server.
enum SettingsCategory {
  /// Theme mode, color palette and language.
  appearance,

  /// Elements shown in the list of records and the folder view.
  list,

  /// Saved filters, continued playback and the cache duration.
  playback,

  /// Online status and announcement banner.
  privacy,

  /// Defaults of share links.
  sharing;

  /// Returns the category with the [name] or null, if there is none.
  static SettingsCategory? parse(Object? name) =>
      values.where((category) => category.name == name).firstOrNull;
}

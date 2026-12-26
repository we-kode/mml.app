/// Category of the settings screen, which groups related settings on a
/// page of its own.
enum SettingsSection {
  /// Online status, backup on the server and the data saved about the
  /// device.
  privacy,

  /// Theme, colors and language.
  appearance,

  /// Display, grouping and filters of the records list.
  records,

  /// Player and resuming of the playback.
  playback,

  /// Share links and their options.
  sharing,

  /// Messages of the server.
  announcements,

  /// Cache of the covers.
  storage,

  /// Server connection and registration.
  connection,

  /// Help, legal information, licenses and version.
  info,
}

/// Choices of the user, what the app shares with the server beyond the data
/// needed to work.
class PrivacyChoices {
  /// Whether admins see the online status.
  final bool onlineStatus;

  /// Whether the favorites are stored on the server.
  final bool favoriteBackup;

  /// Whether the personal settings are stored on the server.
  final bool settingsBackup;

  /// Whether finished plays are reported to the anonymous statistics.
  final bool statistics;

  /// Creates the choices. Nothing is shared by default.
  const PrivacyChoices({
    this.onlineStatus = false,
    this.favoriteBackup = false,
    this.settingsBackup = false,
    this.statistics = false,
  });

  /// Choices, which share everything.
  static const PrivacyChoices all = PrivacyChoices(
    onlineStatus: true,
    favoriteBackup: true,
    settingsBackup: true,
    statistics: true,
  );

  /// Whether at least one choice is on.
  bool get sharesAny =>
      onlineStatus || favoriteBackup || settingsBackup || statistics;

  /// Returns a copy with the given values replaced.
  PrivacyChoices copyWith({
    bool? onlineStatus,
    bool? favoriteBackup,
    bool? settingsBackup,
    bool? statistics,
  }) => PrivacyChoices(
    onlineStatus: onlineStatus ?? this.onlineStatus,
    favoriteBackup: favoriteBackup ?? this.favoriteBackup,
    settingsBackup: settingsBackup ?? this.settingsBackup,
    statistics: statistics ?? this.statistics,
  );

  /// Converts the choices to a json object.
  Map<String, dynamic> toJson() => {
    'onlineStatus': onlineStatus,
    'favoriteBackup': favoriteBackup,
    'settingsBackup': settingsBackup,
    'statistics': statistics,
  };
}

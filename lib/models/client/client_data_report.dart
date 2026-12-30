import 'package:mml_app/models/client/privacy_choices.dart';

/// Copy of the personal data, which the server stores about the client.
class ClientDataReport {
  /// Data stored by the identity service or null, if it could not be loaded.
  final Map<String, dynamic>? identity;

  /// Data stored by the media service or null, if it could not be loaded.
  final Map<String, dynamic>? media;

  /// Time the data was loaded.
  final DateTime loadedAt;

  /// Initializes the report.
  ClientDataReport({this.identity, this.media, DateTime? loadedAt})
    : loadedAt = loadedAt ?? DateTime.now();

  /// Whether a part of the data could not be loaded.
  bool get incomplete => identity == null || media == null;

  /// Name the client was registered with.
  String? get displayName => identity?['displayName'] as String?;

  /// Identification of the device.
  String? get deviceIdentifier => identity?['deviceIdentifier'] as String?;

  /// Time the client was registered.
  DateTime? get registrationDate => _date(identity?['registrationDate']);

  /// Names of the groups of the client.
  List<String> get groups => List<String>.from(
    (identity?['groups'] as List?)?.whereType<String>() ?? const [],
  );

  /// Last time the client contacted the server.
  DateTime? get lastActivity => _date(identity?['lastTokenRefreshDate']);

  /// Latest answer to the privacy consent or null, if the server has none.
  PrivacyChoices? get consent => _consent == null
      ? null
      : PrivacyChoices(
          onlineStatus: _consent!['onlineStatus'] == true,
          favoriteBackup: _consent!['favoriteBackup'] == true,
          settingsBackup: _consent!['settingsBackup'] == true,
          statistics: _consent!['statistics'] == true,
        );

  /// Time of the latest answer to the privacy consent.
  DateTime? get consentDate => _date(_consent?['answeredAt']);

  Map? get _consent => (identity?['consents'] as List?)?.firstOrNull as Map?;

  /// Number of the favorite lists backed up on the server.
  int get favoriteLists => _list('favorites').length;

  /// Number of the favorites backed up on the server.
  int get favoriteEntries => _list('favorites').fold(
    0,
    (sum, list) => sum + ((list as Map)['entries'] as List? ?? []).length,
  );

  /// Categories of the personal settings backed up on the server.
  List<String> get settingsCategories => List<String>.from(
    (media?['settings'] as Map?)?['categories'] ?? const [],
  );

  /// Number of the active share links created by the client.
  int get shareLinks => _list('shareLinks').length;

  /// Number of the announcements addressed to the client.
  int get notifications => _list('notifications').length;

  /// Returns the complete report for the export.
  Map<String, dynamic> toJson() => {
    'loadedAt': loadedAt.toUtc().toIso8601String(),
    'identity': identity,
    'media': media,
  };

  List _list(String key) => media?[key] as List? ?? const [];

  static DateTime? _date(dynamic value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;
}

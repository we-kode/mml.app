import 'package:mml_app/types/settings/settings_category.dart';

/// State of the backup of the personal settings on the server.
class SettingsSyncState {
  /// Whether the user wants the settings to be stored on the server.
  bool enabled;

  /// Whether the server is known to store the settings.
  bool confirmedEnabled;

  /// Time of the last change of [enabled].
  DateTime changedAt;

  /// Categories the user backs up on the server.
  Set<SettingsCategory> categories;

  /// Last known revision of transfers to this client.
  int transferRevision;

  /// Id of the client [transferRevision] belongs to.
  String? clientId;

  /// Creates a state, which backs up all categories by default.
  SettingsSyncState({
    this.enabled = true,
    this.confirmedEnabled = true,
    DateTime? changedAt,
    Set<SettingsCategory>? categories,
    this.transferRevision = 0,
    this.clientId,
  }) : changedAt = changedAt ?? DateTime.fromMillisecondsSinceEpoch(0),
       categories = categories ?? SettingsCategory.values.toSet();

  /// Creates the state from its stored [json] object. Missing or invalid values use the defaults.
  factory SettingsSyncState.fromJson(Map<String, dynamic> json) =>
      SettingsSyncState(
        enabled: json['enabled'] != false,
        confirmedEnabled: json['confirmedEnabled'] != false,
        changedAt: DateTime.fromMillisecondsSinceEpoch(
          json['changedAt'] is int ? json['changedAt'] as int : 0,
        ),
        categories: json['categories'] is List
            ? (json['categories'] as List)
                  .map(SettingsCategory.parse)
                  .nonNulls
                  .toSet()
            : null,
        transferRevision: json['transferRevision'] is int
            ? json['transferRevision'] as int
            : 0,
        clientId: json['clientId'] as String?,
      );

  /// Converts the state to a json object to be stored.
  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'confirmedEnabled': confirmedEnabled,
    'changedAt': changedAt.millisecondsSinceEpoch,
    'categories': categories.map((category) => category.name).toList(),
    'transferRevision': transferRevision,
    'clientId': clientId,
  };
}

import 'package:json_annotation/json_annotation.dart';

part 'share_settings.g.dart';

/// Server settings that control the share links of clients.
@JsonSerializable(createToJson: false)
class ShareSettings {
  /// Whether clients choose validity and usage of their links themselves.
  @JsonKey(defaultValue: false)
  final bool userSettingsAllowed;

  /// Initializes the settings.
  const ShareSettings({this.userSettingsAllowed = false});

  /// Converts a json object/map to the model.
  factory ShareSettings.fromJson(Map<String, dynamic> json) =>
      _$ShareSettingsFromJson(json);
}

import 'package:json_annotation/json_annotation.dart';

part 'share_link_info.g.dart';

/// An active share link of the user. The secret token is not part of it, so the
/// link itself can not be shown again.
@JsonSerializable(createToJson: false)
class ShareLinkInfo {
  /// Id of the link.
  final String id;

  /// Date when the link was created.
  final DateTime createdAt;

  /// Date when the link expires.
  final DateTime expiresAt;

  /// Whether the link can be used only once.
  final bool singleUse;

  /// Whether the recipients can listen to the records in the browser.
  @JsonKey(defaultValue: false)
  final bool allowListening;

  /// Number of the records of the link.
  final int recordCount;

  /// Initializes the link.
  const ShareLinkInfo({
    required this.id,
    required this.createdAt,
    required this.expiresAt,
    required this.singleUse,
    this.allowListening = false,
    required this.recordCount,
  });

  /// Converts a json object/map to the model.
  factory ShareLinkInfo.fromJson(Map<String, dynamic> json) =>
      _$ShareLinkInfoFromJson(json);
}

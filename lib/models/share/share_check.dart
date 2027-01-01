import 'package:json_annotation/json_annotation.dart';

part 'share_check.g.dart';

/// Result of the check, how many of the selected records can be shared.
@JsonSerializable(createToJson: false)
class ShareCheck {
  /// Largest number of records in one link, as long as the server does not
  /// tell another limit.
  static const int defaultLimit = 200;

  /// Number of the records the user is allowed to share.
  @JsonKey(defaultValue: 0)
  final int shareable;

  /// Number of the selected records, including the records of folders.
  @JsonKey(defaultValue: 0)
  final int total;

  /// Largest number of records in one link.
  @JsonKey(defaultValue: defaultLimit)
  final int limit;

  /// Ids of the explicitly selected records the user is allowed to share.
  @JsonKey(defaultValue: <String>[])
  final List<String> shareableRecords;

  /// Initializes the result.
  const ShareCheck({
    this.shareable = 0,
    this.total = 0,
    this.limit = defaultLimit,
    this.shareableRecords = const [],
  });

  /// Converts a json object/map to the model.
  factory ShareCheck.fromJson(Map<String, dynamic> json) =>
      _$ShareCheckFromJson(json);

  /// Whether some, but not all of the selected records can be shared.
  bool get isPartial => shareable > 0 && shareable < total;

  /// Whether more records can be shared than fit into one link.
  bool get isTooLarge => shareable > limit;
}

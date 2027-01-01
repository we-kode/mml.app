import 'package:json_annotation/json_annotation.dart';

part 'client_group.g.dart';

/// Group of the client, whose records the user can hide.
@JsonSerializable(createToJson: false)
class ClientGroup {
  /// Id of the group.
  @JsonKey(defaultValue: '')
  final String id;

  /// Name of the group.
  @JsonKey(defaultValue: '')
  final String name;

  /// Initializes the model.
  const ClientGroup({required this.id, required this.name});

  /// Converts a json object/map to the model.
  factory ClientGroup.fromJson(Map<String, dynamic> json) =>
      _$ClientGroupFromJson(json);
}

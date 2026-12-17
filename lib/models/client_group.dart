/// Group of the client, whose records the user can hide.
class ClientGroup {
  /// Id of the group.
  final String id;

  /// Name of the group.
  final String name;

  /// Initializes the model.
  const ClientGroup({required this.id, required this.name});

  /// Converts a json object/map to the model.
  factory ClientGroup.fromJson(Map<String, dynamic> json) => ClientGroup(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
  );
}

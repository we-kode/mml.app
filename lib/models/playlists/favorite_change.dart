import 'package:mml_app/models/playlists/favorite_change_type.dart';

/// One change of the favorites, which is sent to the server.
class FavoriteChange {
  /// Id of the change in the local outbox or null, if it is not stored.
  final int? id;

  /// Kind of the change.
  final FavoriteChangeType type;

  /// Uuid of the changed list.
  final String listId;

  /// Name of the list.
  final String? name;

  /// Id of the record.
  final String? recordId;

  /// Checksum of the record.
  final String? checksum;

  /// Title of the record.
  final String? title;

  /// Creates a change.
  FavoriteChange({
    required this.type,
    required this.listId,
    this.id,
    this.name,
    this.recordId,
    this.checksum,
    this.title,
  });

  /// Creates a change from a row of the local outbox.
  factory FavoriteChange.fromMap(Map<String, dynamic> map) => FavoriteChange(
    id: map['id'] as int?,
    type: FavoriteChangeType.of(map['type'] as int),
    listId: map['listId'] as String,
    name: map['name'] as String?,
    recordId: map['recordId'] as String?,
    checksum: map['checksum'] as String?,
    title: map['title'] as String?,
  );

  /// Converts the change to a row of the local outbox.
  Map<String, Object?> toMap() => {
    'type': type.value,
    'listId': listId,
    'name': name,
    'recordId': recordId,
    'checksum': checksum,
    'title': title,
  };

  /// Converts the change to the json object of the server.
  Map<String, dynamic> toJson() => {
    'type': type.value,
    'listId': listId,
    if (name != null) 'name': name,
    if (recordId != null) 'recordId': recordId,
    if (checksum != null) 'checksum': checksum,
    if (title != null) 'title': title,
  };
}

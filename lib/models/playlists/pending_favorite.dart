/// A favorite received from the server, whose record is not downloaded yet.
class PendingFavorite {
  /// Uuid of the list.
  final String listId;

  /// Id of the record on the server, when the favorite was saved.
  final String recordId;

  /// Checksum of the record.
  final String checksum;

  /// Title of the record.
  final String? title;

  /// Creates a pending favorite.
  PendingFavorite({
    required this.listId,
    required this.recordId,
    required this.checksum,
    this.title,
  });

  /// Creates the favorite from a database row or a server entry of the list [listId].
  factory PendingFavorite.fromMap(Map<String, dynamic> map, {String? listId}) =>
      PendingFavorite(
        listId: listId ?? map['listId'] as String,
        recordId: map['recordId'] as String,
        checksum: map['checksum'] as String,
        title: map['title'] as String?,
      );

  /// Converts the favorite to a database row.
  Map<String, Object?> toMap() => {
    'listId': listId,
    'recordId': recordId,
    'checksum': checksum,
    'title': title,
  };
}

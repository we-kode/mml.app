/// State of the synchronization of the favorites with the server.
class FavoriteSyncState {
  /// Whether the user wants the favorites to be stored on the server.
  final bool enabled;

  /// Whether the server is known to store the favorites.
  final bool confirmedEnabled;

  /// Time of the last change of [enabled].
  final DateTime changedAt;

  /// Whether all local favorites still have to be uploaded.
  final bool uploadPending;

  /// Uuid of the list, whose upload is in progress.
  final String? uploadListId;

  /// Id of the last uploaded record of the list in progress, an empty text if only the list was uploaded or null, if nothing of the list
  /// was uploaded.
  final String? uploadRecordId;

  /// Last known revision of transfers to this client.
  final int transferRevision;

  /// Creates a state.
  FavoriteSyncState({
    required this.enabled,
    required this.confirmedEnabled,
    required this.changedAt,
    required this.uploadPending,
    required this.transferRevision,
    this.uploadListId,
    this.uploadRecordId,
  });

  /// Creates the state from a database row.
  factory FavoriteSyncState.fromMap(Map<String, dynamic> map) =>
      FavoriteSyncState(
        enabled: map['enabled'] == 1,
        confirmedEnabled: map['confirmedEnabled'] == 1,
        changedAt: DateTime.fromMillisecondsSinceEpoch(map['changedAt'] as int),
        uploadPending: map['uploadPending'] == 1,
        uploadListId: map['uploadListId'] as String?,
        uploadRecordId: map['uploadRecordId'] as String?,
        transferRevision: map['transferRevision'] as int,
      );
}

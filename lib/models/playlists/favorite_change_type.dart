/// Kinds of changes of favorites, which are sent to the server.
enum FavoriteChangeType {
  /// Creates or renames a list.
  upsertList(1),

  /// Deletes a list with its entries.
  deleteList(2),

  /// Adds a record to a list.
  addEntry(3),

  /// Removes a record from a list.
  removeEntry(4);

  /// Value of the type used by the server and the database.
  final int value;

  const FavoriteChangeType(this.value);

  /// Returns the type of the [value].
  static FavoriteChangeType of(int value) =>
      FavoriteChangeType.values.firstWhere((t) => t.value == value);
}

/// Grouping of the records list with the order the server sorts the records
/// in for it.
enum RecordGrouping {
  /// Groups by the day and the album, the default.
  dateAndAlbum(0),

  /// Groups by the day.
  date(0),

  /// Groups by the month.
  month(0),

  /// Groups by the year.
  year(0),

  /// Groups by the album.
  album(1),

  /// Groups by the artist.
  artist(2),

  /// Groups by the genre.
  genre(3),

  /// Groups by the language.
  language(4),

  /// Shows no groups.
  none(0);

  /// Order of the records on the server for the grouping.
  final int sort;

  const RecordGrouping(this.sort);

  /// Returns the grouping stored as [name] or the default.
  static RecordGrouping parse(String? name) => values.firstWhere(
    (value) => value.name == name,
    orElse: () => dateAndAlbum,
  );
}

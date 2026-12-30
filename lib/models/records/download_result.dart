import 'package:mml_app/models/records/record.dart';

/// Result of downloading records into playlists.
class DownloadResult {
  /// Records, which were not added to the playlists.
  final List<Record> failed;

  /// Whether the download stopped, because the server could not be reached anymore.
  final bool interrupted;

  /// Creates a result.
  DownloadResult({this.failed = const [], this.interrupted = false});

  /// Whether all records were added to the playlists.
  bool get completed => failed.isEmpty;
}

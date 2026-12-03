import 'package:json_annotation/json_annotation.dart';

part 'play_report.g.dart';

/// A finished play of a streamed record or livestream, which is reported to the
/// anonymous statistics of the server.
@JsonSerializable(includeIfNull: false, createFactory: false)
class PlayReport {
  /// Id of the played record or null, if a livestream was played.
  final String? recordId;

  /// Id of the played livestream or null, if a record was played.
  final String? livestreamId;

  /// Time the play started.
  @JsonKey(toJson: _toUtc)
  final DateTime startedAt;

  /// Listened time in seconds without pauses.
  final int listenedSeconds;

  /// Whether the record was played to the end.
  final bool completed;

  /// Whether the record was skipped.
  final bool skipped;

  /// Initializes the model.
  PlayReport({
    this.recordId,
    this.livestreamId,
    required this.startedAt,
    required this.listenedSeconds,
    this.completed = false,
    this.skipped = false,
  });

  /// Converts the model to a json object/map.
  Map<String, dynamic> toJson() => _$PlayReportToJson(this);

  static String _toUtc(DateTime value) => value.toUtc().toIso8601String();
}

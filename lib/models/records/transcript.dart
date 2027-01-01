import 'package:json_annotation/json_annotation.dart';

part 'transcript.g.dart';

/// The text of a record, transcribed and prepared by the server.
@JsonSerializable(createToJson: false)
class Transcript {
  /// The prepared text or, if the record was only transcribed, the
  /// transcribed text.
  final String text;

  /// Initializes the model.
  const Transcript({this.text = ''});

  /// Converts a json object/map to the model.
  factory Transcript.fromJson(Map<String, dynamic> json) =>
      _$TranscriptFromJson(json);
}

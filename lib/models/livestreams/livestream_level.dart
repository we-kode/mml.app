import 'package:json_annotation/json_annotation.dart';

part 'livestream_level.g.dart';

/// Loudness of a livestream, every value between 0 (silence) and 1 (full
/// scale).
@JsonSerializable(createToJson: false)
class LivestreamLevel {
  /// Loudness of the whole signal.
  @JsonKey(defaultValue: 0.0)
  final double level;

  /// Loudness of 8 frequency bands from 90 Hz to 8 kHz, lowest first.
  @JsonKey(defaultValue: <double>[])
  final List<double> bands;

  /// Initializes the loudness.
  const LivestreamLevel({required this.level, this.bands = const []});

  /// Converts a json object/map to the model.
  factory LivestreamLevel.fromJson(Map<String, dynamic> json) =>
      _$LivestreamLevelFromJson(json);
}

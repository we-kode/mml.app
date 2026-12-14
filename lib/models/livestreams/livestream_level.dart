/// Loudness of a livestream, every value between 0 (silence) and 1 (full
/// scale).
class LivestreamLevel {
  /// Loudness of the whole signal.
  final double level;

  /// Loudness of 8 frequency bands from 90 Hz to 8 kHz, lowest first.
  final List<double> bands;

  /// Initializes the loudness.
  const LivestreamLevel({required this.level, this.bands = const []});

  /// Converts a json object/map to the model.
  factory LivestreamLevel.fromJson(Map<String, dynamic> json) =>
      LivestreamLevel(
        level: (json['level'] as num?)?.toDouble() ?? 0,
        bands: [
          for (final band in json['bands'] as List? ?? const [])
            (band as num).toDouble(),
        ],
      );
}

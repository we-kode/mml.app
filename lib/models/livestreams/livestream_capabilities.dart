import 'package:json_annotation/json_annotation.dart';

part 'livestream_capabilities.g.dart';

/// Paths of the server for listening to livestreams in real time with WebRTC
/// and with HLS as fallback. Servers before 4.1.0 have none.
@JsonSerializable(createToJson: false)
class LivestreamCapabilities {
  /// Path of the WHEP endpoint, in which `{id}` is replaced by the id of the
  /// livestream.
  final String whep;

  /// Path of the HLS playlist, in which `{id}` is replaced by the id of the
  /// livestream.
  final String hls;

  /// Initializes the capabilities.
  const LivestreamCapabilities({required this.whep, required this.hls});

  /// Reads the capabilities sent by the server.
  factory LivestreamCapabilities.fromJson(Map<String, dynamic> json) =>
      _$LivestreamCapabilitiesFromJson(json);

  /// Returns the address of the WHEP endpoint of the livestream [id].
  Uri whepUrl(String serverName, String id) =>
      Uri.parse('https://$serverName${whep.replaceAll('{id}', id)}');

  /// Returns the address of the HLS playlist of the livestream [id].
  Uri hlsUrl(String serverName, String id) =>
      Uri.parse('https://$serverName${hls.replaceAll('{id}', id)}');
}

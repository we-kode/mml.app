import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Plays a livestream in one way, e.g. with WebRTC or HLS.
abstract class LiveBackend {
  /// Connects to the livestream at [url] with the [headers] of the server and
  /// plays it. Throws a LiveException, if the livestream can not be played.
  Future<void> start(Uri url, Map<String, String> headers);

  /// Stops the playback and closes the connection.
  Future<void> stop();

  /// Emits, when the playback breaks after it started.
  Stream<void> get lost;

  /// Time, by which the playback is behind the received audio.
  Duration get delay;

  /// Shows the picture of the livestream from its first frame on, or null,
  /// while no picture is received.
  ValueListenable<Widget?> get video;
}

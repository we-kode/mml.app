/// State of the playback of a livestream.
enum LivePlaybackState {
  /// Nothing is played.
  idle,

  /// The connection to the livestream is established.
  connecting,

  /// The livestream plays.
  playing,

  /// The listener wants to listen, but the livestream sends nothing or the
  /// connection broke. The playback starts again by itself.
  waiting,

  /// The listener wants to listen, but the network lets no way through, which
  /// the device supports, e.g. iOS before 17 without WebRTC. The playback
  /// starts again by itself, e.g. in another network.
  unreachable,

  /// The listener paused the playback.
  paused,
}

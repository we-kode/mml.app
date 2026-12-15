/// Way a livestream is played.
enum LiveWay {
  /// Real time with WebRTC.
  webRtc,

  /// Low latency HLS, if WebRTC does not reach the server.
  hls,
}

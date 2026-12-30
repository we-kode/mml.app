/// Reason, why a livestream could not be played.
enum LiveFailure {
  /// The livestream sends nothing at the moment.
  offline,

  /// The access token was rejected.
  unauthorized,

  /// The way to the server does not work, another way may.
  network,
}

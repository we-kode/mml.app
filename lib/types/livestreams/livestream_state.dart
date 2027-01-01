/// State of a livestream on the server.
enum LivestreamState {
  /// Stopped by an admin.
  stopped(0),

  /// Started, but the source sends nothing.
  offline(1),

  /// The source sends and clients can listen.
  online(2),

  /// The source is connected as soon as somebody listens.
  standby(3),

  /// The source can not be used.
  error(4),

  /// Started recently and the source did not send yet.
  connecting(5),

  /// The source stopped a short time ago and often comes back.
  sourceLost(6);

  /// Value of the state sent by the server.
  final int value;

  const LivestreamState(this.value);

  /// Returns the state of the [value] sent by the server. Servers before 4.1.0
  /// send no state, their livestreams are treated as online.
  static LivestreamState fromValue(int? value) =>
      values.firstWhere((state) => state.value == value, orElse: () => online);

  /// Whether a listener can start the livestream right now.
  bool get isLive => this == online || this == standby;
}

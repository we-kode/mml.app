import 'package:mml_app/types/livestream_state.dart';

/// One connection to the livestream hub of the server.
abstract class LivestreamHubConnection {
  /// Connects to the hub. Throws, if the connection can not be established.
  Future<void> start();

  /// Closes the connection without calling the close callback.
  Future<void> stop();
}

/// Creates a connection, which reports changed states of livestreams to
/// [onStatus] and an unplanned end of the connection to [onClose].
typedef LivestreamHubConnector = Future<LivestreamHubConnection> Function(
  void Function(String id, LivestreamState state) onStatus,
  void Function() onClose,
);

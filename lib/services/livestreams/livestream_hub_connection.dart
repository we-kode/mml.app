import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/types/livestreams/livestream_state.dart';

/// One connection to the livestream hub of the server.
abstract class LivestreamHubConnection {
  /// Connects to the hub. Throws, if the connection can not be established.
  Future<void> start();

  /// Closes the connection without calling the close callback.
  Future<void> stop();

  /// Receives the loudness of the livestream [id], while it may be played.
  Future<void> subscribeLevels(String id);

  /// Stops receiving the loudness of the livestream [id].
  Future<void> unsubscribeLevels(String id);
}

/// Creates a connection, which reports changed states of livestreams to
/// [onStatus], an unplanned end of the connection to [onClose] and the
/// loudness of subscribed livestreams to [onLevel].
typedef LivestreamHubConnector = Future<LivestreamHubConnection> Function(
  void Function(String id, LivestreamState state) onStatus,
  void Function() onClose,
  void Function(String id, LivestreamLevel level) onLevel,
);

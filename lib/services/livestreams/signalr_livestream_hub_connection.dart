import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/services/livestreams/livestream_hub_connection.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/types/livestream_state.dart';
import 'package:signalr_pure/signalr_pure.dart';

/// Connection to the livestream hub of the server with SignalR, authenticated
/// with the current access token.
class SignalRLivestreamHubConnection implements LivestreamHubConnection {
  /// Event of the server with the id and the state of a livestream.
  static const String statusEvent = 'LIVESTREAM_STATUS';

  /// Event of the server with the id and the loudness of a livestream.
  static const String levelsEvent = 'LIVESTREAM_LEVELS';

  final HubConnection _connection;

  bool _stopped = false;

  SignalRLivestreamHubConnection._(this._connection);

  /// Creates a connection with the server name, app key and access token of
  /// the secure storage.
  static Future<LivestreamHubConnection> create(
    void Function(String id, LivestreamState state) onStatus,
    void Function() onClose,
    void Function(String id, LivestreamLevel level) onLevel,
  ) async {
    final store = SecureStorageService.getInstance();
    final serverName = await store.get(
      SecureStorageService.serverNameStorageKey,
    );
    final appKey = await store.get(SecureStorageService.appKeyStorageKey);
    final accessToken = await store.get(
      SecureStorageService.accessTokenStorageKey,
    );
    final connection =
        (HubConnectionBuilder()
              ..url = 'https://$serverName/hub/livestream'
              ..httpConnectionOptions = HttpConnectionOptions(
                headers: {
                  'App-Key': '$appKey',
                  'Authorization': 'Bearer $accessToken',
                },
              )
              ..logLevel = LogLevel.error
              ..reconnect = false)
            .build();
    final hub = SignalRLivestreamHubConnection._(connection);
    connection.on(statusEvent, (args) {
      final status = args.isNotEmpty ? args.first : null;
      if (status is Map && status['id'] is String) {
        onStatus(
          status['id'] as String,
          LivestreamState.fromValue((status['state'] as num?)?.toInt()),
        );
      }
    });
    connection.on(levelsEvent, (args) {
      final level = args.isNotEmpty ? args.first : null;
      if (level is Map && level['id'] is String) {
        onLevel(
          level['id'] as String,
          LivestreamLevel.fromJson(Map<String, dynamic>.from(level)),
        );
      }
    });
    connection.onclose((_) {
      if (!hub._stopped) {
        onClose();
      }
    });
    return hub;
  }

  @override
  Future<void> start() => _connection.startAsync();

  @override
  Future<void> subscribeLevels(String id) =>
      _connection.invokeAsync('SubscribeLevels', [id]);

  @override
  Future<void> unsubscribeLevels(String id) =>
      _connection.invokeAsync('UnsubscribeLevels', [id]);

  @override
  Future<void> stop() async {
    _stopped = true;
    await _connection.stopAsync();
  }
}

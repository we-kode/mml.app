import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/livestream_hub.dart';
import 'package:mml_app/services/livestream_hub_connection.dart';
import 'package:mml_app/types/livestream_state.dart';
import 'package:signalr_pure/signalr_pure.dart' show HttpException;

class FakeConnection implements LivestreamHubConnection {
  final Object? error;
  bool started = false;
  bool stopped = false;

  FakeConnection([this.error]);

  @override
  Future<void> start() async {
    if (error != null) {
      throw error!;
    }
    started = true;
  }

  @override
  Future<void> stop() async => stopped = true;
}

void main() {
  late List<FakeConnection> connections;
  late List<Object?> errors;
  late void Function(String, LivestreamState) sendStatus;
  late void Function() close;
  late int refreshes;
  late LivestreamHubService hub;

  setUp(() {
    connections = [];
    errors = [];
    refreshes = 0;
    hub = LivestreamHubService.test(
      (onStatus, onClose) async {
        sendStatus = onStatus;
        close = onClose;
        final connection = FakeConnection(
          errors.isEmpty ? null : errors.removeAt(0),
        );
        connections.add(connection);
        return connection;
      },
      () => null,
      () async => refreshes++,
    );
  });

  test('connects once for several users and forwards states', () async {
    hub.retain();
    hub.retain();
    await pumpEventQueue();

    expect(connections, hasLength(1));
    expect(hub.isConnected, isTrue);
    final statuses = <(String, LivestreamState)>[];
    final subscription = hub.statusChanges.listen(statuses.add);
    sendStatus('id1', LivestreamState.offline);
    await pumpEventQueue();
    expect(statuses, [('id1', LivestreamState.offline)]);
    await subscription.cancel();
  });

  test(
    'a user returning within the linger time keeps the connection',
    () async {
      hub.retain();
      await pumpEventQueue();

      hub.release();
      hub.retain();
      await pumpEventQueue();

      expect(connections, hasLength(1));
      expect(connections.single.stopped, isFalse);
    },
  );

  test(
    'connects again with a new connection after an unplanned close',
    () async {
      hub.retain();
      await pumpEventQueue();

      close();
      await pumpEventQueue();

      expect(connections, hasLength(2));
      expect(connections.last.started, isTrue);
      expect(hub.isConnected, isTrue);
    },
  );

  test('a rejected token is refreshed before connecting again', () async {
    errors.add(HttpException('Unauthorized', 401));

    hub.retain();
    await pumpEventQueue();

    expect(refreshes, 1);
    expect(connections, hasLength(2));
    expect(hub.isConnected, isTrue);
  });
}

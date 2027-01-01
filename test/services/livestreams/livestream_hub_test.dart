import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';
import 'package:mml_app/services/livestreams/livestream_hub_connection.dart';
import 'package:mml_app/types/livestreams/livestream_state.dart';
import 'package:signalr_pure/signalr_pure.dart' show HttpException;

class FakeConnection implements LivestreamHubConnection {
  final Set<String> levels = {};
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

  @override
  Future<void> subscribeLevels(String id) async => levels.add(id);

  @override
  Future<void> unsubscribeLevels(String id) async => levels.remove(id);
}

void main() {
  late List<FakeConnection> connections;
  late List<Object?> errors;
  late void Function(String, LivestreamState) sendStatus;
  late void Function() close;
  late void Function(String, LivestreamLevel) sendLevel;
  late int refreshes;
  late LivestreamHubService hub;

  setUp(() {
    connections = [];
    errors = [];
    refreshes = 0;
    hub = LivestreamHubService.test(
      (onStatus, onClose, onLevel) async {
        sendStatus = onStatus;
        close = onClose;
        sendLevel = onLevel;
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
    'subscribes the loudness once and again after a new connection',
    () async {
      hub.subscribeLevels('id1');
      hub.subscribeLevels('id1');
      await pumpEventQueue();
      expect(connections.single.levels, {'id1'});

      final levels = <(String, LivestreamLevel)>[];
      final subscription = hub.levelChanges.listen(levels.add);
      sendLevel('id1', const LivestreamLevel(level: 0.5));
      await pumpEventQueue();
      expect(levels.single.$2.level, 0.5);

      close();
      await pumpEventQueue();
      expect(connections.last.levels, {'id1'});

      hub.unsubscribeLevels('id1');
      expect(connections.last.levels, {'id1'});
      hub.unsubscribeLevels('id1');
      expect(connections.last.levels, isEmpty);
      await subscription.cancel();
    },
  );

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

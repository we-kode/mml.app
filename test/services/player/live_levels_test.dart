import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/livestreams/livestream_level.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';
import 'package:mml_app/services/livestreams/livestream_hub_connection.dart';
import 'package:mml_app/services/player/live/live_levels.dart';

class FakeConnection implements LivestreamHubConnection {
  final Set<String> levels = {};

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> subscribeLevels(String id) async => levels.add(id);

  @override
  Future<void> unsubscribeLevels(String id) async => levels.remove(id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const frame = Duration(microseconds: 16667);
  late FakeConnection connection;
  late void Function(String, LivestreamLevel) sendLevel;
  late DateTime now;
  late Duration delay;
  late LiveLevels levels;

  LivestreamLevel loud([double value = 1]) =>
      LivestreamLevel(level: value, bands: List.filled(8, value));

  setUp(() async {
    connection = FakeConnection();
    now = DateTime(2026);
    delay = Duration.zero;
    final hub = LivestreamHubService.test(
      (onStatus, onClose, onLevel) async {
        sendLevel = onLevel;
        return connection;
      },
      () => null,
      () async {},
    );
    levels = LiveLevels(
      const TestVSync(),
      () => delay,
      hub: hub,
      now: () => now,
    );
    levels.listen('id1');
    await pumpEventQueue();
  });

  tearDown(() => levels.dispose());

  test('values rise quickly and fall slowly on every frame rate', () {
    expect(LiveLevels.ease(0, 1, 1 / 60), closeTo(LiveLevels.rise, 1e-9));
    expect(LiveLevels.ease(1, 0, 1 / 60), closeTo(1 - LiveLevels.fall, 1e-9));

    var at60 = 0.0;
    for (var i = 0; i < 6; i++) {
      at60 = LiveLevels.ease(at60, 1, 1 / 60);
    }
    var at30 = 0.0;
    for (var i = 0; i < 3; i++) {
      at30 = LiveLevels.ease(at30, 1, 1 / 30);
    }
    expect(at30, closeTo(at60, 1e-9));
  });

  test('subscribes the loudness only while listening', () async {
    expect(connection.levels, {'id1'});

    levels.listen(null);
    await pumpEventQueue();

    expect(connection.levels, isEmpty);
  });

  test('received values are shown after the playback delay', () async {
    delay = const Duration(seconds: 2);
    sendLevel('id1', loud());
    await pumpEventQueue();

    levels.tick(frame);
    expect(levels.frame.value.level, 0);

    now = now.add(const Duration(seconds: 2));
    levels.tick(frame * 2);
    expect(levels.frame.value.level, greaterThan(0.3));
    expect(levels.frame.value.bands, everyElement(greaterThan(0.3)));
  });

  test('values of other livestreams are ignored', () async {
    sendLevel('id2', loud());
    await pumpEventQueue();

    levels.tick(frame);

    expect(levels.frame.value.level, 0);
  });

  test('without new values the loudness falls to silence', () async {
    sendLevel('id1', loud());
    await pumpEventQueue();
    levels.tick(frame);
    final shown = levels.frame.value.level;

    now = now.add(LiveLevels.staleAfter + const Duration(milliseconds: 1));
    levels.tick(frame * 2);

    expect(levels.frame.value.level, lessThan(shown));
  });

  test('after listening ends the loudness falls to exact silence', () async {
    sendLevel('id1', loud());
    await pumpEventQueue();
    levels.tick(frame);
    levels.listen(null);

    for (var i = 2; i < 200; i++) {
      levels.tick(frame * i);
    }

    expect(levels.frame.value.level, 0);
    expect(levels.frame.value.bands, everyElement(0));
  });
}

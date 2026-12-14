import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';
import 'package:mml_app/services/livestreams/livestream_hub_connection.dart';
import 'package:mml_app/services/player/live/live_backend.dart';
import 'package:mml_app/services/player/live/live_exception.dart';
import 'package:mml_app/services/player/live/live_playback.dart';
import 'package:mml_app/types/live_failure.dart';
import 'package:mml_app/types/live_playback_state.dart';
import 'package:mml_app/types/live_way.dart';
import 'package:mml_app/types/livestream_state.dart';

class FakeBackend implements LiveBackend {
  @override
  Duration get delay => Duration.zero;

  final LiveWay way;
  final LiveFailure? failure;
  final StreamController<void> lostController = StreamController.broadcast();
  Uri? url;
  bool stopped = false;

  FakeBackend(this.way, this.failure);

  @override
  Stream<void> get lost => lostController.stream;

  @override
  Future<void> start(Uri url, Map<String, String> headers) async {
    this.url = url;
    if (failure != null) {
      throw LiveException(failure!);
    }
  }

  @override
  Future<void> stop() async => stopped = true;
}

class FakeConnection implements LivestreamHubConnection {
  final Set<String> levels = {};
  bool stopped = false;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async => stopped = true;

  @override
  Future<void> subscribeLevels(String id) async => levels.add(id);

  @override
  Future<void> unsubscribeLevels(String id) async => levels.remove(id);
}

void main() {
  const capabilities = LivestreamCapabilities(
    whep: '/livestream/webrtc/live/{id}/whep',
    hls: '/livestream/hls/live/{id}/index.m3u8',
  );
  late List<FakeBackend> backends;
  late Map<LiveWay, List<LiveFailure?>> results;
  late void Function(String id, LivestreamState state) sendStatus;
  late int refreshes;
  late DateTime now;
  late LivePlaybackService service;
  late Livestream livestream;

  setUp(() {
    backends = [];
    results = {LiveWay.webRtc: [], LiveWay.hls: []};
    refreshes = 0;
    now = DateTime(2026);
    livestream = Livestream(recordId: 'id1', title: 'Radio');
    final hub = LivestreamHubService.test(
      (onStatus, onClose, onLevel) async {
        sendStatus = onStatus;
        return FakeConnection();
      },
      () => null,
      () async {},
    );
    service = LivePlaybackService.test(
      (way) {
        final planned = results[way]!;
        final backend = FakeBackend(
          way,
          planned.isEmpty ? null : planned.removeAt(0),
        );
        backends.add(backend);
        return backend;
      },
      () async => {'Authorization': 'Bearer token'},
      () async => 'mml.example',
      () async => refreshes++,
      hub,
      null,
      now: () => now,
    );
  });

  tearDown(() => service.stop());

  test('plays with WebRTC at the WHEP address of the livestream', () async {
    await service.play(livestream, capabilities);

    expect(service.state, LivePlaybackState.playing);
    expect(service.way, LiveWay.webRtc);
    expect(
      backends.single.url.toString(),
      'https://mml.example/livestream/webrtc/live/id1/whep',
    );
  });

  test('tries WebRTC first again when the HLS preference expired', () async {
    results[LiveWay.webRtc]!.add(LiveFailure.network);
    await service.play(livestream, capabilities);
    expect(service.way, LiveWay.hls);

    now = now.add(LivePlaybackService.hlsPreference);
    await service.pause();
    await service.resume();

    expect(service.way, LiveWay.webRtc);
    expect(backends.map((b) => b.way), [
      LiveWay.webRtc,
      LiveWay.hls,
      LiveWay.webRtc,
    ]);
  });

  test('falls back to HLS and tries it first the next time', () async {
    results[LiveWay.webRtc]!.add(LiveFailure.network);

    await service.play(livestream, capabilities);
    expect(service.way, LiveWay.hls);
    expect(
      backends.last.url.toString(),
      'https://mml.example/livestream/hls/live/id1/index.m3u8',
    );

    await service.pause();
    await service.resume();
    expect(backends.last.way, LiveWay.hls);
    expect(backends, hasLength(3));
  });

  test(
    'waits while the livestream is offline and plays as soon as it sends',
    () async {
      results[LiveWay.webRtc]!.add(LiveFailure.offline);

      await service.play(livestream, capabilities);
      expect(service.state, LivePlaybackState.waiting);
      expect(service.intendsToPlay, isTrue);
      expect(backends.map((b) => b.way), [LiveWay.webRtc]);

      sendStatus('other', LivestreamState.online);
      await Future<void>.delayed(Duration.zero);
      expect(service.state, LivePlaybackState.waiting);

      sendStatus('id1', LivestreamState.online);
      await pumpEventQueue();
      expect(service.state, LivePlaybackState.playing);
      expect(livestream.state, LivestreamState.online);
    },
  );

  test('connects again after a break instead of ending the playback', () async {
    await service.play(livestream, capabilities);
    final first = backends.single;

    first.lostController.add(null);
    await pumpEventQueue();

    expect(first.stopped, isTrue);
    expect(backends, hasLength(2));
    expect(service.state, LivePlaybackState.playing);
  });

  test('pause closes the session and resume opens a new one', () async {
    await service.play(livestream, capabilities);

    await service.pause();
    expect(backends.single.stopped, isTrue);
    expect(service.state, LivePlaybackState.paused);
    expect(service.intendsToPlay, isFalse);

    await service.resume();
    expect(backends, hasLength(2));
    expect(service.state, LivePlaybackState.playing);
  });

  test('a rejected token is refreshed once and the way tried again', () async {
    results[LiveWay.webRtc]!.add(LiveFailure.unauthorized);

    await service.play(livestream, capabilities);

    expect(refreshes, 1);
    expect(backends.map((b) => b.way), [LiveWay.webRtc, LiveWay.webRtc]);
    expect(service.state, LivePlaybackState.playing);
  });

  test('a prepared livestream does not connect until it is resumed', () async {
    await service.play(livestream, capabilities, autoPlay: false);

    expect(backends, isEmpty);
    expect(service.state, LivePlaybackState.paused);
  });
}

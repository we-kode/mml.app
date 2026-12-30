import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart' as mml;
import 'package:mml_app/services/common/router.dart';

class _Handler extends Fake implements MMLAudioHandler {
  final StreamController<bool> playing = StreamController.broadcast();

  @override
  double currentSeekPosition = 0;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<PlaybackEvent> get playbackEventStream => const Stream.empty();

  @override
  Stream<bool> get playingStream => playing.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('updates the state, when the playing state changes', () async {
    final handler = _Handler();
    final service = PlayerService.getInstance()..audioHandler = handler;
    final state = service.playerState = mml.PlayerState(handler);
    service.initializeListeners();
    addTearDown(() => service.playerState = null);
    var notified = 0;
    state.addListener(() => notified++);

    handler.playing.add(true);
    await pumpEventQueue();

    expect(notified, 1);
  });

  testWidgets('starts the audio service again after a failed initialization', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final service = PlayerService.getInstance();
    final start = service.startAudioService;
    addTearDown(() => service.startAudioService = start);
    var starts = 0;
    service.startAudioService = (_) async {
      starts++;
      if (starts == 1) {
        throw PlatformException(code: 'unavailable');
      }
      return _Handler();
    };

    final first = service.initializeAudioHandler(context);
    expect(identical(first, service.initializeAudioHandler(context)), isTrue);
    await expectLater(first, throwsA(isA<PlatformException>()));
    await service.initializeAudioHandler(context);
    await service.initializeAudioHandler(context);

    expect(starts, 2);
  });
  testWidgets('lists below a nested route still get the played record', (
    tester,
  ) async {
    final router = RouterService.getInstance();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: router.navigatorKey,
        home: Navigator(
          onGenerateRoute: (settings) => PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                const SizedBox(),
          ),
        ),
      ),
    );
    final records = <Record?>[];
    final subscription = PlayerService.getInstance().onRecordChanged.stream
        .listen(records.add);
    addTearDown(subscription.cancel);

    unawaited(router.pushNestedRoute('/favorites'));
    await tester.pumpAndSettle();
    await router.popNestedRoute();
    await tester.pumpAndSettle();
    final record = Record(recordId: '1', checksum: '1');
    PlayerService.getInstance().onRecordChanged.add(record);
    await tester.pump();

    expect(records, [record]);
  });
}

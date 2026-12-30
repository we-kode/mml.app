import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/components/player/mini_player_slot.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/types/common/storage_key.dart';

class _Handler extends Fake implements MMLAudioHandler {
  @override
  Record? currentRecord;

  @override
  String? filter;

  @override
  ID3TagFilter? tagFilter;

  @override
  double currentSeekPosition = 0;

  @override
  bool get isPlaying => true;

  @override
  bool get isLoading => false;

  @override
  bool get isWaiting => false;

  @override
  bool get isUnreachable => false;

  @override
  bool get isLive => false;

  @override
  bool get shuffle => false;

  @override
  double get speed => 1;

  @override
  Duration get liveDelay => Duration.zero;

  @override
  ValueListenable<Widget?> get liveVideo => ValueNotifier(null);

  @override
  PlayerRepeatMode get repeat => PlayerRepeatMode.none;

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Stream<PlaybackEvent> get playbackEventStream => const Stream.empty();

  @override
  Stream<bool> get playingStream => const Stream.empty();

  @override
  Future<void> playRecord(
    Record record, {
    Duration? startAt,
    bool autoPlay = true,
  }) async => currentRecord = record;
}

void main() {
  final service = PlayerService.getInstance();
  final record = Record(
    recordId: 'r1',
    checksum: '',
    title: 'Song',
    duration: 120,
  );

  Future<void> show(WidgetTester tester) async {
    service.startAudioService = (_) async => _Handler();
    addTearDown(() {
      service.isOpen.value = false;
      service.playerState = null;
    });
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: RouterService.getInstance().navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Navigator(
                  onGenerateRoute: (_) =>
                      MaterialPageRoute(builder: (_) => const SizedBox()),
                ),
              ),
              const MiniPlayerSlot(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> play(WidgetTester tester, {bool autoPlay = true}) async {
    await service.play(record, null, null, autoPlay: autoPlay);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  // one test, as the audio service is started once for all of them
  testWidgets('only a record started by the user opens the full player', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await show(tester);
    await play(tester, autoPlay: false);
    expect(find.byType(FullPlayer), findsNothing);

    // the mini player is chosen in the settings
    service.isOpen.value = false;
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.miniPlayerStart.key: 'true',
    });
    await play(tester);
    expect(find.byType(FullPlayer), findsNothing);

    service.isOpen.value = false;
    FlutterSecureStorage.setMockInitialValues({});
    await play(tester);
    expect(find.byType(FullPlayer), findsOneWidget);

    // a player shown already keeps its size
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await play(tester);
    expect(find.byType(FullPlayer), findsNothing);
  });
}

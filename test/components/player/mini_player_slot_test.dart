import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/components/player/mini_player.dart';
import 'package:mml_app/components/player/mini_player_slot.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart' as mml;

class _Handler extends Fake implements MMLAudioHandler {
  @override
  Record? currentRecord = Record(
    recordId: 'r1',
    checksum: '',
    title: 'Song',
    artist: 'Choir',
    duration: 120,
  );

  @override
  double currentSeekPosition = 0;

  @override
  bool isPlaying = true;

  @override
  bool isLoading = false;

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
  Future<void> stop() async => isPlaying = false;
}

void main() {
  testWidgets('the pill sinks away with the last record, then its place '
      'closes', (tester) async {
    final handler = _Handler();
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    service.isOpen.value = true;
    addTearDown(() {
      service.playerState = null;
      service.isOpen.value = false;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(
          body: Column(
            children: [
              Expanded(child: SizedBox.expand()),
              MiniPlayerSlot(),
            ],
          ),
        ),
      ),
    );
    final open = tester.getSize(find.byType(MiniPlayerSlot)).height;
    expect(open, greaterThanOrEqualTo(MiniPlayer.height));

    // the playback ends: the record is gone at once
    handler.currentRecord = null;
    service.playerState?.update();
    service.isOpen.value = false;
    service.playerState = null;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Song'), findsOneWidget);
    expect(find.text('Choir'), findsOneWidget);
    final closing = tester.getSize(find.byType(MiniPlayerSlot)).height;
    expect(closing, lessThan(open));
    expect(closing, greaterThan(0));

    await tester.pumpAndSettle();
    expect(find.byType(MiniPlayer), findsNothing);
    expect(tester.getSize(find.byType(MiniPlayerSlot)).height, 0);
  });

  testWidgets('fits a small phone with twice the font size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final handler = _Handler();
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    service.isOpen.value = true;
    addTearDown(() {
      service.playerState = null;
      service.isOpen.value = false;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          body: Column(
            children: [
              Expanded(child: SizedBox.expand()),
              MiniPlayerSlot(),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // an overflow would fail the test
    expect(find.text('Song'), findsOneWidget);
    expect(find.text('Choir'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
  });

  testWidgets('stop and next turn into each other quickly without error', (
    tester,
  ) async {
    final handler = _Handler()..isPlaying = false;
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    service.isOpen.value = true;
    addTearDown(() {
      service.playerState = null;
      service.isOpen.value = false;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: Center(child: MiniPlayerSlot())),
      ),
    );

    // paused: stop, loading the next record: next, paused again: stop
    for (final loading in [true, false, true, false]) {
      handler.isLoading = loading;
      service.playerState?.update();
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Stop playback'), findsOneWidget);
  });

  testWidgets('stopping in the full player closes both players without '
      'error', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final handler = _Handler();
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    service.isOpen.value = true;
    addTearDown(() {
      service.playerState = null;
      service.isOpen.value = false;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => FullPlayer.open(context),
                    child: const Text('open'),
                  ),
                ),
              ),
              const MiniPlayerSlot(),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(FullPlayer), findsOneWidget);

    await tester.tap(find.byTooltip('Stop playback'));
    await tester.pump();
    // the pill is gone at once, while the full player slides away
    expect(find.byType(MiniPlayer), findsNothing);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(FullPlayer), findsNothing);
    expect(find.byType(MiniPlayer), findsNothing);
  });

  testWidgets('cover, title and progress fly between both players', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final handler = _Handler();
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    service.isOpen.value = true;
    addTearDown(() {
      service.playerState = null;
      service.isOpen.value = false;
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(
          body: Column(
            children: [
              Expanded(child: SizedBox.expand()),
              MiniPlayerSlot(),
            ],
          ),
        ),
      ),
    );
    final miniTitle = tester.getRect(find.text('Song'));

    await tester.tap(find.text('Choir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // halfway the title flies above the pill, larger than in the pill
    final flying = tester.getRect(find.text('Song').last);
    expect(flying.top, lessThan(miniTitle.top));
    expect(flying.height, greaterThan(miniTitle.height));

    await tester.pumpAndSettle();
    expect(find.byType(FullPlayer), findsOneWidget);
    await tester.tap(find.byTooltip('Minimize player'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(FullPlayer), findsNothing);
    expect(tester.getRect(find.text('Song')), miniTitle);
  });
}

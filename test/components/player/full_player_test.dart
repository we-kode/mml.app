import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/components/player/player_speed_button.dart';
import 'package:mml_app/components/player/record_queue_carousel.dart';
import 'package:mml_app/components/player/waveform_seek_bar.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart' as mml;
import 'package:mml_app/theme/wkd_space.dart';

class _Handler extends Fake implements MMLAudioHandler {
  _Handler(this.currentRecord, {this.shuffle = false, this.speed = 1});

  @override
  Record? currentRecord;

  @override
  final bool shuffle;

  final List<Record> next = [
    Record(recordId: 'n1', checksum: '', title: 'Next one'),
  ];

  @override
  double currentSeekPosition = 0;

  @override
  bool get isPlaying => false;

  @override
  bool get isLoading => false;

  @override
  bool get isWaiting => false;

  @override
  bool get isUnreachable => false;

  @override
  bool get isLive => false;

  @override
  Duration get liveDelay => Duration.zero;

  @override
  ValueListenable<Widget?> get liveVideo => ValueNotifier(null);

  @override
  PlayerRepeatMode get repeat => PlayerRepeatMode.none;

  @override
  double speed;

  @override
  Future<List<Record>> upcoming({int count = 10}) async => next;
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    _Handler handler, {
    double textScale = 1,
  }) async {
    final service = PlayerService.getInstance()..audioHandler = handler;
    service.playerState = mml.PlayerState(handler);
    addTearDown(() => service.playerState = null);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: FullPlayer(key: ObjectKey(handler)),
      ),
    );
    await tester.pump();
  }

  Record record({bool transcript = false}) => Record(
    recordId: 'r1',
    checksum: '',
    title: 'Song',
    duration: 120,
    hasTranscript: transcript,
  );

  testWidgets('offers the text only for a record with a text', (tester) async {
    await pump(tester, _Handler(record()));
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Text'), findsNothing);

    await pump(tester, _Handler(record(transcript: true)));
    expect(find.text('Text'), findsOneWidget);
  });

  testWidgets('shows the records played next instead of the cover', (
    tester,
  ) async {
    await pump(tester, _Handler(record()));

    await tester.tap(find.text('Up next'));
    await tester.pumpAndSettle();

    expect(find.byType(RecordQueueCarousel), findsOneWidget);
    expect(find.byType(CarouselView), findsOneWidget);
    expect(find.text('Next one'), findsOneWidget);
  });

  testWidgets('shows the tabs above the cover', (tester) async {
    await pump(tester, _Handler(record()));

    expect(
      tester.getTopLeft(find.text('Up next')).dy,
      lessThan(tester.getTopLeft(find.text('Song')).dy),
    );
  });

  testWidgets('keeps a single tab as wide as its label, centered', (
    tester,
  ) async {
    await pump(tester, _Handler(record()));

    final tab = tester.getRect(
      find.ancestor(of: find.text('Up next'), matching: find.byType(InkWell)),
    );
    final screen = tester.getRect(find.byType(FullPlayer));
    expect(tab.width, lessThan(screen.width / 2));
    expect(tab.center.dx, closeTo(screen.center.dx, 1));
  });

  testWidgets('shows no plain seek bar, while the waveform loads', (
    tester,
  ) async {
    await pump(tester, _Handler(record()));

    expect(find.byType(Slider), findsNothing);
    expect(find.byType(WaveformSeekBar), findsNothing);
  });

  testWidgets('shows the total time at the right below the seek bar', (
    tester,
  ) async {
    await pump(tester, _Handler(record()));

    final times = find.descendant(
      of: find.byType(Wrap),
      matching: find.byType(Text),
    );
    final screen = tester.getRect(find.byType(FullPlayer));
    expect(
      tester.getTopRight(times.last).dx,
      closeTo(screen.right - WkdSpace.s6, 1),
    );
    expect(tester.getTopLeft(times.first).dy, tester.getTopLeft(times.last).dy);
  });

  testWidgets('fits a small phone with twice the font size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pump(tester, _Handler(record()), textScale: 2);

    // an overflow would fail the test
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Song'), findsOneWidget);
  });

  Color? pillColor(WidgetTester tester) =>
      (tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byType(PlayerSpeedButton),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration
              as BoxDecoration?)
          ?.color;

  testWidgets('shows the normal speed as label, which raises it', (
    tester,
  ) async {
    final handler = _Handler(record());
    await pump(tester, handler);

    expect(pillColor(tester)?.a, 0);

    await tester.tap(find.text('1x'));
    expect(handler.speed, 1.25);
  });

  testWidgets('shows another speed as filled pill at the same place', (
    tester,
  ) async {
    await pump(tester, _Handler(record()));
    final normal = tester.getCenter(find.byType(PlayerSpeedButton));
    final height = tester.getSize(find.byType(PlayerSpeedButton)).height;

    await pump(tester, _Handler(record(), speed: 1.5));
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.byType(PlayerSpeedButton)));
    expect(pillColor(tester), theme.colorScheme.secondaryContainer);
    expect(find.text('1.5x'), findsOneWidget);
    expect(tester.getSize(find.byType(PlayerSpeedButton)).height, height);
    expect(tester.getCenter(find.byType(PlayerSpeedButton)).dy, normal.dy);
  });

  testWidgets('disables the records played next while shuffle is on', (
    tester,
  ) async {
    await pump(tester, _Handler(record(), shuffle: true));

    final tab = tester.widget<InkWell>(
      find.ancestor(of: find.text('Up next'), matching: find.byType(InkWell)),
    );
    expect(tab.onTap, isNull);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Tooltip &&
            w.message == "With shuffle, what plays next can't be predicted.",
      ),
      findsOneWidget,
    );
  });
}

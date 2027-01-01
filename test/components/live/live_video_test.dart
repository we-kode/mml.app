import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_video.dart';
import 'package:mml_app/components/live/live_video_player.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/views/livestreams/video_fullscreen.dart';

void main() {
  late List<MethodCall> app;
  late List<MethodCall> system;

  setUp(() {
    app = [];
    system = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('de.wekode.mml'),
      (call) async => app.add(call),
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      system.add(call);
      return null;
    });
  });

  Widget host(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  testWidgets('keeps the screen on only while a picture is shown', (
    tester,
  ) async {
    final video = ValueNotifier<Widget?>(null);
    await tester.pumpWidget(
      host(LiveVideo(video: video, placeholder: const Text('placeholder'))),
    );
    expect(find.text('placeholder'), findsOneWidget);
    expect(app, isEmpty);

    video.value = const Text('picture');
    await tester.pump();
    expect(find.text('picture'), findsOneWidget);
    expect(app.map((c) => (c.method, c.arguments)), [('keepScreenOn', true)]);

    video.value = null;
    await tester.pump();
    expect(app.last.arguments, isFalse);

    video.value = const Text('picture');
    await tester.pumpWidget(host(const SizedBox()));
    expect(app.map((c) => c.arguments), [true, false, true, false]);
  });

  testWidgets('keeps the screen on, while one of two views shows a picture', (
    tester,
  ) async {
    final video = ValueNotifier<Widget?>(const SizedBox());
    final second = ValueNotifier(true);
    await tester.pumpWidget(
      host(
        ValueListenableBuilder<bool>(
          valueListenable: second,
          builder: (context, shown, _) => Column(
            children: [
              LiveVideo(video: video, placeholder: const SizedBox()),
              if (shown) LiveVideo(video: video, placeholder: const SizedBox()),
            ],
          ),
        ),
      ),
    );

    second.value = false;
    await tester.pump();

    expect(app.map((c) => c.arguments), [true]);
  });

  testWidgets('full screen turns to landscape and gives the orientation back', (
    tester,
  ) async {
    await tester.pumpWidget(host(const VideoFullscreen(child: SizedBox())));

    final orientations = system.where(
      (c) => c.method == 'SystemChrome.setPreferredOrientations',
    );
    expect(orientations.single.arguments, [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);

    await tester.pumpWidget(host(const SizedBox()));

    expect(orientations.last.arguments, isEmpty);
    expect(
      system
          .lastWhere((c) => c.method == 'SystemChrome.setEnabledSystemUIMode')
          .arguments,
      'SystemUiMode.edgeToEdge',
    );
  });

  group('overlay', () {
    late ValueNotifier<Widget?> video;
    late List<String> actions;

    Widget player({bool playing = true}) => host(
      Scaffold(
        body: LiveVideoPlayer(
          video: video,
          placeholder: const SizedBox(),
          title: 'Radio',
          playing: playing,
          fullscreen: false,
          onPlayPause: () => actions.add('playPause'),
          onClose: () => actions.add('close'),
          onFullscreen: () => actions.add('fullscreen'),
        ),
      ),
    );

    double opacity(WidgetTester tester) =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    setUp(() {
      video = ValueNotifier(const SizedBox());
      actions = [];
    });

    testWidgets('shows title, close, play and full screen at their places', (
      tester,
    ) async {
      await tester.pumpWidget(player());
      final size = tester.getSize(find.byType(LiveVideoPlayer));

      expect(find.text('Radio'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Radio')).dx, lessThan(40));
      final close = tester.getCenter(find.byTooltip('Close'));
      expect(close.dx, greaterThan(size.width - 60));
      expect(close.dy, lessThan(60));
      final play = tester.getCenter(find.byTooltip('Pause'));
      expect(play.dx, closeTo(size.width / 2, 1));
      expect(play.dy, greaterThan(size.height - 60));
      final fullscreen = tester.getCenter(find.byTooltip('Full screen'));
      expect(fullscreen.dx, greaterThan(size.width - 60));
      expect(fullscreen.dy, greaterThan(size.height - 60));

      await tester.tap(find.byTooltip('Pause'));
      await tester.tap(find.byTooltip('Close'));
      await tester.tap(find.byTooltip('Full screen'));
      expect(actions, ['playPause', 'close', 'fullscreen']);
    });

    testWidgets('hides while the picture plays and shows again on a touch', (
      tester,
    ) async {
      await tester.pumpWidget(player());
      expect(opacity(tester), 1);

      await tester.pump(LiveVideoPlayer.hideAfter);
      expect(opacity(tester), 0);

      await tester.tapAt(const Offset(200, 200));
      await tester.pump();
      expect(opacity(tester), 1);

      await tester.pump(LiveVideoPlayer.hideAfter);
      expect(opacity(tester), 0);
    });

    testWidgets('stays shown while paused or without picture', (tester) async {
      await tester.pumpWidget(player(playing: false));
      await tester.pump(LiveVideoPlayer.hideAfter * 2);
      expect(opacity(tester), 1);

      video.value = null;
      await tester.pumpWidget(player());
      await tester.pump(LiveVideoPlayer.hideAfter * 2);
      expect(opacity(tester), 1);
    });

    testWidgets('keeps the buttons off a camera cutout on both sides', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(800, 400),
              padding: EdgeInsets.only(left: 40),
            ),
            child: LiveVideoPlayer(
              video: video,
              placeholder: const SizedBox(),
              title: 'Radio',
              playing: true,
              fullscreen: true,
              onPlayPause: () {},
              onClose: () {},
              onFullscreen: () {},
            ),
          ),
        ),
      );

      final right = tester.getSize(find.byType(LiveVideoPlayer)).width;
      expect(
        tester.getTopRight(find.byTooltip('Close')).dx,
        lessThanOrEqualTo(right - 52),
      );
      expect(tester.getTopLeft(find.text('Radio')).dx, greaterThan(40));
    });
  });
}

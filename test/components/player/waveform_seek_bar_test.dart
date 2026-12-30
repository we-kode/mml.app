import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/waveform_painter.dart';
import 'package:mml_app/components/player/waveform_seek_bar.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/records/waveform.dart';
import 'package:mml_app/types/common/storage_key.dart';

final _record = Record(recordId: 'r', checksum: 'c');

/// Saved records with the peaks saved on the device.
class _Files extends Fake implements FileService {
  final Map<String, List<int>> saved = {};

  @override
  Future<List<int>?> peaks(Record record) async => saved[record.checksum];

  @override
  Future<void> savePeaks(Record record, List<int> peaks) async =>
      saved[record.checksum!] = peaks;
}

class _Server extends Fake implements ApiService {
  /// Answer of the server, a status code answers with an error.
  Object? answer;

  int requests = 0;

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) async {
    requests++;
    final requestOptions = RequestOptions(path: path);
    if (answer is int) {
      throw DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: answer as int,
        ),
      );
    }
    return Response<T>(requestOptions: requestOptions, data: answer as T);
  }
}

void main() {
  Future<Rect> show(
    WidgetTester tester, {
    required int peaks,
    required double value,
    required double max,
    List<double>? changes,
    List<double>? ends,
    bool playing = false,
  }) async {
    // the time moves on with the pumped time
    WaveformSeekBar.elapsed = () => Duration(
      microseconds: tester.binding.clock.now().microsecondsSinceEpoch,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 248,
              child: WaveformSeekBar(
                peaks: List.generate(peaks, (i) => i % 256),
                value: value,
                max: max,
                onChanged: (v) => changes?.add(v),
                onChangeEnd: (v) => ends?.add(v),
                playing: playing,
              ),
            ),
          ),
        ),
      ),
    );
    return tester.getRect(find.byType(CustomPaint).last);
  }

  // a minute: 30 bars of 2 seconds, rounded up to one part of 32 bars
  const minute = 60 * 1000.0;
  const part = 32 * WaveformPainter.slot;

  testWidgets('starts a short record in the middle, too', (tester) async {
    final ends = <double>[];
    await show(tester, peaks: 30, value: 0, max: minute, ends: ends);
    await tester.pump();

    final list = tester.getRect(find.byType(ListView));
    await tester.tapAt(list.center + const Offset(part / 4, 0));
    expect(ends.single, closeTo(minute / 4, 500));
  });

  testWidgets('is a slider for screen readers, which steps on and back', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final ends = <double>[];
    await show(tester, peaks: 50, value: 50, max: 100, ends: ends);

    final slider = find.semantics.byPredicate(
      (node) => node.flagsCollection.isSlider,
    );
    expect(slider, findsOne);

    tester.semantics.increase(slider);
    tester.semantics.decrease(slider);
    expect(ends, [closeTo(55, 0.1), closeTo(45, 0.1)]);
    handle.dispose();
  });

  testWidgets('keeps the tapped position, while the player still loads', (
    tester,
  ) async {
    await show(tester, peaks: 30, value: 0, max: minute);
    await tester.pump();
    final list = tester.getRect(find.byType(ListView));
    await tester.tapAt(list.center + const Offset(part / 4, 0));
    await tester.pump();

    // the player reports the old position once more
    await show(tester, peaks: 30, value: 0, max: minute);
    await tester.pumpAndSettle();

    final painter =
        tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter
            as WaveformPainter;
    expect(painter.progress, closeTo(0.25, 0.02));
  });

  group('a record too long for the width', () {
    // 30 minutes: 900 bars of 2 seconds, far more than fit into 200 dp,
    // rounded up to 29 parts of 32 bars
    const max = 30 * 60 * 1000.0;

    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;

    const total = 928 * WaveformPainter.slot;

    testWidgets('starts in the middle with at most two seconds per bar', (
      tester,
    ) async {
      await show(tester, peaks: 900, value: 0, max: max);
      await tester.pump();

      expect(find.byType(ListView), findsOneWidget);
      expect(position(tester).pixels, 0);
      expect(position(tester).maxScrollExtent, closeTo(total, 0.1));
    });

    testWidgets('keeps the played position in the middle', (tester) async {
      await show(tester, peaks: 900, value: max / 2, max: max);
      await tester.pumpAndSettle();

      expect(position(tester).pixels, closeTo(total / 2, 0.5));
    });

    double at(double time) => time / max * total;

    testWidgets('moves on evenly while playing, one device pixel per frame', (
      tester,
    ) async {
      await show(tester, peaks: 900, value: max / 2, max: max, playing: true);
      await tester.pump();
      final ratio = tester.view.devicePixelRatio;

      // a second: 4 dp at 3 device pixels per dp, about 12 frames instead
      // of one per vsync
      var frames = 0;
      var last = position(tester).pixels;
      for (var i = 0; i < 63; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = position(tester).pixels;
        if (now != last) {
          frames++;
          expect((now - last) * ratio, closeTo(1, 0.01));
        }
        last = now;
      }
      expect(frames, closeTo(at(1000) * ratio, 1));
      expect(last, closeTo(at(max / 2 + 1000), 1 / ratio));

      final painter =
          tester.widget<CustomPaint>(find.byType(CustomPaint).last).painter
              as WaveformPainter;
      expect(painter.progress, closeTo(last / total, 0.0001));
    });

    testWidgets('a reported position does not interrupt the movement', (
      tester,
    ) async {
      await show(tester, peaks: 900, value: max / 2, max: max, playing: true);
      await tester.pump(const Duration(seconds: 1));
      final ratio = tester.view.devicePixelRatio;
      final before = position(tester).pixels;

      // the player reports the position it reached
      await show(
        tester,
        peaks: 900,
        value: max / 2 + 1000,
        max: max,
        playing: true,
      );
      await tester.pump();
      expect((position(tester).pixels - before).abs() * ratio, lessThan(1.5));
      await tester.pump(const Duration(milliseconds: 500));
      expect(position(tester).pixels, closeTo(at(max / 2 + 1500), 1 / ratio));
    });

    testWidgets('catches up with a reported position evenly, without a jump', (
      tester,
    ) async {
      final ratio = tester.view.devicePixelRatio;
      Future<void> follow(Duration time) async {
        var last = position(tester).pixels;
        for (var i = 0; i < time.inMilliseconds ~/ 16; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          final now = position(tester).pixels;
          expect(now, greaterThanOrEqualTo(last));
          expect((now - last) * ratio, lessThanOrEqualTo(1.01));
          last = now;
        }
      }

      // the sound starts later than the playback is reported
      await show(tester, peaks: 900, value: max / 2, max: max, playing: true);
      await tester.pump();
      await follow(const Duration(seconds: 1));
      await show(
        tester,
        peaks: 900,
        value: max / 2 + 600,
        max: max,
        playing: true,
      );
      await follow(const Duration(seconds: 1));
      await show(
        tester,
        peaks: 900,
        value: max / 2 + 1600,
        max: max,
        playing: true,
      );
      await follow(const Duration(milliseconds: 500));

      expect(position(tester).pixels, closeTo(at(max / 2 + 2100), 0.5));
    });

    testWidgets('keeps an even pace over the reported positions', (
      tester,
    ) async {
      final ratio = tester.view.devicePixelRatio;
      final steps = <int>[];
      var frame = 0;
      Future<void> follow() async {
        var last = position(tester).pixels;
        for (var i = 0; i < 62; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          frame++;
          final now = position(tester).pixels;
          if (now != last) {
            expect((now - last) * ratio, closeTo(1, 0.01));
            steps.add(frame);
          }
          last = now;
        }
      }

      await show(tester, peaks: 900, value: max / 2, max: max, playing: true);
      await tester.pump();
      // reports a little off, as the player does
      for (final reported in [1030.0, 1990.0, 3020.0]) {
        await follow();
        await show(
          tester,
          peaks: 900,
          value: max / 2 + reported,
          max: max,
          playing: true,
        );
      }

      // 4 dp at 3 device pixels per dp: a step about every 5.6 frames
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i] - steps[i - 1], inInclusiveRange(4, 7));
      }
    });

    testWidgets('stands still while paused', (tester) async {
      await show(tester, peaks: 900, value: max / 2, max: max);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(position(tester).pixels, closeTo(at(max / 2), 0.5));
    });

    testWidgets('moves the waveform with the finger and seeks to the middle', (
      tester,
    ) async {
      final changes = <double>[];
      final ends = <double>[];
      await show(
        tester,
        peaks: 900,
        value: max / 2,
        max: max,
        changes: changes,
        ends: ends,
      );
      await tester.pumpAndSettle();
      final list = tester.getRect(find.byType(ListView));

      // dragged to the left, a later time moves into the middle
      final gesture = await tester.startGesture(list.center);
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(position(tester).pixels, greaterThan(total / 2));
      expect(
        changes.last,
        closeTo(position(tester).pixels / total * max, 1000),
      );

      await gesture.up();
      await tester.pump();
      expect(ends.single, changes.last);
      expect(ends.single, greaterThan(max / 2));
    });

    testWidgets('seeks to the tapped time', (tester) async {
      final ends = <double>[];
      await show(tester, peaks: 900, value: 0, max: max, ends: ends);
      await tester.pump();

      // the waveform starts in the middle
      final list = tester.getRect(find.byType(ListView));
      await tester.tapAt(list.center + const Offset(40, 0));
      expect(ends.single, closeTo(40 / total * max, 1000));
    });
  });

  group('peaks', () {
    late _Server server;
    late _Files files;
    late WaveformService service;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = _Server();
      files = _Files();
      service = WaveformService.withApi(server, files);
    });

    test('are saved with the record for offline playback', () async {
      server.answer = [0, 255];

      await service.save(_record);

      expect(files.saved['c'], [0, 255]);
    });

    test('of a saved record come from the device', () async {
      files.saved['c'] = [7, 8];

      expect(await service.peaks(_record), [7, 8]);
      expect(server.requests, 0);
    });

    test('are loaded once and kept', () async {
      server.answer = [0, 255];

      expect(await service.peaks(_record), [0, 255]);
      expect(await service.peaks(_record), [0, 255]);
      expect(server.requests, 1);
    });

    test('are known at once, when they are loaded', () async {
      server.answer = [0, 255];
      expect(service.loaded(_record), isNull);

      await service.peaks(_record);

      expect(service.loaded(_record), [0, 255]);
    });

    test('are missing on servers before the waveform', () async {
      server.answer = 404;

      expect(await service.peaks(_record), isNull);
      expect(await service.peaks(_record), isNull);
      expect(server.requests, 1);
    });

    test('are not loaded for the plain seek bar', () async {
      FlutterSecureStorage.setMockInitialValues({
        StorageKey.plainSeekBar.key: 'true',
      });
      server.answer = [1];

      expect(await service.peaks(_record), isNull);
      expect(server.requests, 0);
      expect(service.plainSeekBar, isTrue);
      expect(service.loaded(_record), isNull);
    });
  });
}

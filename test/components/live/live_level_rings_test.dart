import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_level_rings.dart';
import 'package:mml_app/components/live/live_level_rings_painter.dart';
import 'package:mml_app/services/player/live/live_levels.dart';

void main() {
  LiveLevelFrame frameOf(double value) =>
      (level: value, bands: List.filled(8, value), phase: 1);

  testWidgets('the rings follow the loudness around the child', (tester) async {
    final frame = ValueNotifier(frameOf(0));
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: LiveLevelRings(
            frame: frame,
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    );

    frame.value = frameOf(1);
    await tester.pump();

    expect(tester.getSize(find.byType(LiveLevelRings)), const Size(48, 48));
    expect(tester.takeException(), isNull);
  });

  test('silence paints no rings', () {
    final canvas = _RecordingCanvas();
    LiveLevelRingsPainter(
      ValueNotifier(frameOf(0)),
      const Color(0xFF0000FF),
    ).paint(canvas, const Size(48, 48));
    expect(canvas.paths, 0);

    LiveLevelRingsPainter(
      ValueNotifier(frameOf(0.5)),
      const Color(0xFF0000FF),
    ).paint(canvas, const Size(48, 48));
    expect(canvas.paths, LiveLevelRingsPainter.ringCount);
  });
}

class _RecordingCanvas extends Fake implements Canvas {
  int paths = 0;

  @override
  void drawPath(Path path, Paint paint) => paths++;
}

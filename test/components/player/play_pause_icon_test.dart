import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/play_pause_icon.dart';
import 'package:mml_app/components/player/play_pause_painter.dart';

void main() {
  Future<void> show(WidgetTester tester, bool playing) => tester.pumpWidget(
    MaterialApp(
      home: Center(child: PlayPauseIcon(playing: playing)),
    ),
  );

  double pause(WidgetTester tester) =>
      (tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(PlayPauseIcon),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as PlayPausePainter)
          .pause;

  double angle(WidgetTester tester) {
    final transform = tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(PlayPauseIcon),
            matching: find.byType(Transform),
          ),
        )
        .transform;
    return atan2(transform.entry(1, 0), transform.entry(0, 0));
  }

  testWidgets('play turns by a quarter into pause and back', (tester) async {
    await show(tester, false);
    expect(pause(tester), 0);
    expect(angle(tester), closeTo(0, 1e-6));

    await show(tester, true);
    await tester.pump(const Duration(milliseconds: 200));
    expect(pause(tester), inExclusiveRange(0, 1));
    expect(angle(tester), inExclusiveRange(0, pi / 2));

    await tester.pumpAndSettle();
    expect(pause(tester), 1);
    expect(angle(tester), closeTo(pi / 2, 1e-6));

    await show(tester, false);
    await tester.pumpAndSettle();
    expect(pause(tester), 0);
    expect(angle(tester), closeTo(0, 1e-6));
  });

  testWidgets('changes at once without motion', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PlayPauseIcon(playing: false),
        ),
      ),
    );
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: PlayPauseIcon(playing: true),
        ),
      ),
    );
    await tester.pump();

    expect(pause(tester), 1);
  });
}

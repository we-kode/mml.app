import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_progress_line.dart';

void main() {
  testWidgets('the played part grows from the start of the full line', (
    tester,
  ) async {
    // loose constraints like in the mini player
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            child: Align(
              alignment: Alignment.topCenter,
              child: PlayerProgressLine(progress: 0.25),
            ),
          ),
        ),
      ),
    );

    final line = tester.getRect(find.byType(PlayerProgressLine));
    final played = tester.getRect(
      find.descendant(
        of: find.byType(PlayerProgressLine),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(line.width, 200);
    expect(played.left, line.left);
    expect(played.width, closeTo(50, 0.1));
  });
}

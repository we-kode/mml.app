import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/intro/qr_scanner.dart';
import 'package:mml_app/theme/wkd_space.dart';

void main() {
  const corners = [
    Offset(100, 200),
    Offset(300, 200),
    Offset(300, 400),
    Offset(100, 400),
  ];

  test('frames the code on a screen of the size of the picture', () {
    expect(
      QrScanner.frameOnScreen(
        corners,
        const Size(400, 800),
        const Size(400, 800),
      ),
      const Rect.fromLTRB(100, 200, 300, 400).inflate(WkdSpace.s3),
    );
  });

  test('frames the code on a screen, which crops the picture', () {
    // The picture is scaled by 2 to 500 x 1000 and cut 100 at the
    // left and the right.
    expect(
      QrScanner.frameOnScreen(
        corners,
        const Size(250, 500),
        const Size(300, 1000),
      ),
      const Rect.fromLTRB(100, 400, 500, 800).inflate(WkdSpace.s3),
    );
  });

  test('turns the picture in landscape', () {
    expect(
      QrScanner.frameOnScreen(
        corners,
        const Size(800, 400),
        const Size(400, 800),
        landscape: true,
      ),
      const Rect.fromLTRB(100, 200, 300, 400).inflate(WkdSpace.s3),
    );
  });

  test('has no frame without corners', () {
    expect(
      QrScanner.frameOnScreen(
        const [],
        const Size(400, 800),
        const Size(400, 800),
      ),
      isNull,
    );
  });
}

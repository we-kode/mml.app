import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/player/waveform_clock.dart';

void main() {
  const max = 60000.0;
  late Duration now;
  late WaveformClock clock;

  setUp(() {
    now = Duration.zero;
    clock = WaveformClock(() => now);
  });

  double position(double known, {bool running = true, double speed = 1}) =>
      clock.position(known, running: running, speed: speed, max: max);

  void pass(int milliseconds) => now += Duration(milliseconds: milliseconds);

  test('moves on with the speed, while the record plays', () {
    position(1000, speed: 1.5);
    pass(400);
    expect(position(1000, speed: 1.5), 1600);

    pass(400);
    expect(position(1000, running: false), 1000);
  });

  test('waits for the next report and at the end of the record', () {
    position(1000);
    pass(5000);
    expect(position(1000), 1000 + WaveformClock.ahead.inMilliseconds);

    position(max - 100);
    pass(500);
    expect(position(max - 100), max);
  });

  test('catches up a small difference evenly and jumps a large one', () {
    position(1000);
    pass(500);
    // reported 200 ms ahead of the shown position
    expect(position(1700), 1500);
    pass(1000);
    expect(position(1700), closeTo(2700, 0.01));

    expect(position(20000), 20000);
  });

  test('tells the time until the next pixel', () {
    position(1000);
    Duration wait(double pixels, {double perMillisecond = 0.01}) =>
        clock.untilNextPixel(
          1000,
          pixels: pixels,
          pixelsPerMillisecond: perMillisecond,
        );

    // half a pixel at 10 pixels per second
    expect(wait(10.5), const Duration(milliseconds: 50));
    // very slow waveforms are checked regularly
    expect(wait(10.5, perMillisecond: 0.0001), WaveformClock.idle);
    // ahead of the reports nothing moves
    pass(5000);
    expect(wait(10.5), WaveformClock.idle);

    position(1000, running: false);
    expect(wait(10.5), WaveformClock.idle);
  });
}

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// Returns delegates, which replace the colors of a Lottie animation, that
/// are keys of [colors], by their values. The opacity of the animation is
/// kept. Other colors keep their value.
LottieDelegates lottieColors(Map<Color, Color> colors) {
  final replacements = {
    for (final entry in colors.entries) entry.key.toARGB32() & 0xFFFFFF: entry.value,
  };
  Color resolve(Color start, Color? end, double progress) =>
      replacements[start.toARGB32() & 0xFFFFFF]?.withValues(alpha: start.a) ??
      Color.lerp(start, end, progress)!;

  return LottieDelegates(
    values: [
      ValueDelegate.color(
        const ['**'],
        callback: (info) => resolve(
          info.startValue!,
          info.endValue,
          info.interpolatedKeyframeProgress,
        ),
      ),
      ValueDelegate.strokeColor(
        const ['**'],
        callback: (info) => resolve(
          info.startValue!,
          info.endValue,
          info.interpolatedKeyframeProgress,
        ),
      ),
    ],
  );
}

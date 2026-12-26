import 'package:flutter/widgets.dart';
import 'package:mml_app/components/common/render_measure_size.dart';

/// Reports the height of its [child], whenever the child is laid out.
///
/// Nothing is reported while the child is not laid out, e.g. on a route
/// covered by another route.
class MeasureSize extends SingleChildRenderObjectWidget {
  /// Called with the laid out height at the end of the frame.
  final ValueChanged<double> onHeight;

  /// Creates the widget reporting the height of [child] to [onHeight].
  const MeasureSize({super.key, required this.onHeight, super.child});

  @override
  RenderMeasureSize createRenderObject(BuildContext context) =>
      RenderMeasureSize(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMeasureSize renderObject,
  ) {
    renderObject.onHeight = onHeight;
  }
}

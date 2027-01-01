import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Reports the height of its child after every layout of the child.
class RenderMeasureSize extends RenderProxyBox {
  /// Called with the laid out height at the end of the frame.
  ValueChanged<double> onHeight;

  /// Creates the render object reporting heights to [onHeight].
  RenderMeasureSize(this.onHeight);

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

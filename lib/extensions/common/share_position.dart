import 'package:flutter/widgets.dart';

/// Place of a widget on the screen for the share dialog of the system.
extension SharePosition on BuildContext {
  /// Area of the widget, from which the share dialog opens on tablets, null,
  /// if it is not shown.
  Rect? get sharePosition {
    final box = findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }
}

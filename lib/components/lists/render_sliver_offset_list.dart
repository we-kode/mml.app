import 'package:flutter/rendering.dart';

/// A sliver placing box children at precomputed layout offsets.
///
/// The offsets contain the start of every child and the end of the last
/// child, so that positions and indices are found without summing up the
/// extents of all children.
class RenderSliverOffsetList extends RenderSliverVariedExtentList {
  /// Creates the sliver with the layout [offsets] of its children.
  RenderSliverOffsetList({
    required super.childManager,
    required super.itemExtentBuilder,
    required this._offsets,
  });

  List<double> _offsets;

  /// Start of every child followed by the end of the last child.
  set offsets(List<double> value) {
    if (identical(value, _offsets)) {
      return;
    }
    _offsets = value;
    markNeedsLayout();
  }

  // The deprecated item extent parameters are optional or untyped, so that
  // the overrides stay valid, when Flutter removes them.

  @override
  double indexToLayoutOffset(Object itemExtent, [int? index]) {
    final i = index ?? itemExtent as int;
    return _offsets.isEmpty ? 0 : _offsets[i.clamp(0, _offsets.length - 1)];
  }

  @override
  int getMinChildIndexForScrollOffset(
    double scrollOffset, [
    double? itemExtent,
  ]) => _indexAt(scrollOffset);

  @override
  int getMaxChildIndexForScrollOffset(
    double scrollOffset, [
    double? itemExtent,
  ]) => _indexAt(scrollOffset);

  @override
  double computeMaxScrollOffset(
    SliverConstraints constraints, [
    double? itemExtent,
  ]) => _offsets.isEmpty ? 0 : _offsets.last;

  int _indexAt(double scrollOffset) {
    var low = 1;
    var high = _offsets.length - 1;
    if (scrollOffset <= 0 || high < 1) {
      return 0;
    }

    while (low < high) {
      final mid = (low + high) >> 1;
      if (_offsets[mid] < scrollOffset) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }

    return low - 1;
  }
}

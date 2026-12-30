import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:mml_app/components/lists/list_grouping.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';

/// Position in a list: the index of the first visible row and the scrolled
/// distance into it.
typedef ScrollAnchor = (int, double);

/// Heights and positions of the rows of a list. All rows have the height of
/// the highest one, which is measured offstage, so the position of every row
/// is known without building it.
class ListLayout {
  /// Number of rows measured in one frame.
  static const int measuredAtOnce = 150;

  final ListGrouping _grouping;
  final ScrollController _controller;

  /// Height of a group header.
  double? headerExtent;

  double? _rowExtent;
  bool _needsMeasure = true;
  bool _remeasure = true;
  Expando<bool> _measured = Expando();
  List<int> _measuring = [];
  List<double> _offsets = [];

  /// Initializes the layout of the rows, which the [_controller] scrolls.
  ListLayout(this._grouping, this._controller);

  /// Whether the height of the rows is known.
  bool get isMeasured => _rowExtent != null;

  /// Whether loaded rows, that were not measured yet, must be measured.
  bool get needsMeasure => _needsMeasure;

  /// Start of every row followed by the end of the last row.
  List<double> get offsets => _offsets;

  /// Measures all rows again, whose height may have changed. The current
  /// height is kept until then.
  void remeasure() {
    _needsMeasure = true;
    _remeasure = true;
    _measured = Expando();
  }

  /// Takes over changed items. The rows are measured again, if all items are
  /// [loading].
  void onItemsChanged({required bool loading}) {
    _needsMeasure = true;
    if (loading) {
      _rowExtent = null;
      remeasure();
    }
    _computeOffsets();
  }

  /// Chooses and returns the indices of the loaded rows measured in this
  /// frame.
  List<int> startMeasuring(ModelList items) {
    _measuring = [];
    for (
      var i = 0;
      i < items.length && _measuring.length < measuredAtOnce;
      i++
    ) {
      if (items[i] != null && _measured[items[i]!] == null) {
        _measuring.add(i);
      }
    }
    return _measuring;
  }

  /// Takes over the measured [height] of the rows. The row height only grows,
  /// unless all rows are measured again.
  void setRowExtent(double height, ModelList items) {
    for (final i in _measuring) {
      if (items[i] case final ModelBase item) {
        _measured[item] = true;
      }
    }
    _needsMeasure = _measuring.length == measuredAtOnce;
    _rowExtent = _remeasure || _rowExtent == null
        ? height
        : max(_rowExtent!, height);
    _remeasure = false;
    _computeOffsets();
  }

  void _computeOffsets() {
    final items = _grouping.items();
    if (items == null || _rowExtent == null) {
      _offsets = [];
      return;
    }

    _offsets = List.filled(items.length + 1, 0);
    for (var index = 0; index < items.length; index++) {
      _offsets[index + 1] = _offsets[index] + _extent(index);
    }
  }

  double _extent(int index) =>
      (_grouping.hasHeader(index) ? headerExtent ?? 0 : 0) +
      (_grouping.hasTile(index) ? _rowExtent! + _grouping.gap(index) : 0);

  /// Returns the shown position or null, if nothing is shown.
  ScrollAnchor? anchor() {
    if (!_controller.hasClients) {
      return null;
    }

    final pixels = _controller.position.pixels;
    for (var index = 0; index + 1 < _offsets.length; index++) {
      if (pixels < _offsets[index + 1]) {
        return (index, pixels - _offsets[index]);
      }
    }

    return null;
  }

  /// Corrects the scroll position, so that the row of the [anchor] stays in
  /// place.
  void restore(ScrollAnchor? anchor) {
    if (anchor == null || !_controller.hasClients || _offsets.isEmpty) {
      return;
    }

    final (index, within) = anchor;
    final pixels = _offsets[min(index, _offsets.length - 1)] + within;
    final position = _controller.position;
    if (pixels != position.pixels) {
      position.correctPixels(pixels);
    }
  }
}

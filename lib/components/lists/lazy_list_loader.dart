import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mml_app/models/common/model_list.dart';

/// Function loading [take] items of a list starting from [offset].
typedef LoadWindowFunction = Future<ModelList> Function(int offset, int take);

/// Loads the items of a lazy list in windows around the requested positions.
///
/// At most one window is loaded at a time, always around the position
/// requested last, and results of loads started before the last [reload] are
/// dropped.
class LazyListLoader {
  static const int _initialTake = 100;
  static const int _take = 150;
  static const int _before = 50;
  static const int _prefetch = 25;

  /// Loads the items of one window.
  final LoadWindowFunction load;

  /// Called with the change of the loaded items, which must be applied by
  /// the caller, e.g. inside `setState`.
  final void Function(VoidCallback apply) onChanged;

  ModelList? _items;
  bool _isLoading = true;
  int _generation = 0;
  bool _busy = false;
  int? _wanted;

  /// Creates a loader, that loads the windows with [load] and reports
  /// changes to [onChanged].
  LazyListLoader({required this.load, required this.onChanged});

  /// The loaded items or null, before the first load finished.
  ModelList? get items => _items;

  /// Indicates whether the list is loaded from the beginning.
  bool get isLoading => _isLoading;

  /// Reloads the list from the beginning and drops all pending loads.
  void reload() {
    final generation = ++_generation;
    _busy = false;
    _wanted = null;
    onChanged(() => _isLoading = true);
    load(0, _initialTake).catchError((_) => ModelList([], 0, 0)).then((value) {
      if (generation != _generation) {
        return;
      }

      onChanged(() {
        _items = value;
        _isLoading = false;
      });
    });
  }

  /// Requests the item at [index] and its surrounding items to be loaded.
  void request(int index) {
    final items = _items;
    if (_isLoading || items == null || !_needsLoad(items, index)) {
      return;
    }

    _wanted = index;
    if (!_busy) {
      _busy = true;
      Future.microtask(_loadWanted);
    }
  }

  bool _isMissing(ModelList items, int index) =>
      index >= 0 && index < items.length && items[index] == null;

  bool _needsLoad(ModelList items, int index) =>
      _isMissing(items, index) ||
      _isMissing(items, index - _prefetch) ||
      _isMissing(items, index + _prefetch);

  void _loadWanted() {
    final items = _items;
    final index = _wanted;
    if (items == null || index == null || !_needsLoad(items, index)) {
      _busy = false;
      return;
    }

    final generation = _generation;
    load(max(0, index - _before), _take).then(
      (value) {
        if (generation != _generation) {
          return;
        }

        onChanged(() {
          if (value.totalCount == _items!.totalCount) {
            _items!.merge(value);
          } else {
            _items = value;
          }
        });

        // Stops, when the load did not provide the wanted items.
        if (_wanted == index && _needsLoad(_items!, index)) {
          _busy = false;
          return;
        }

        _loadWanted();
      },
      onError: (_, _) {
        if (generation == _generation) {
          _busy = false;
        }
      },
    );
  }
}

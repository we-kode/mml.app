import 'package:flutter/foundation.dart';

/// Notifier, which stays silent after it was disposed, e.g. when a request
/// ends after its screen was closed.
mixin DisposableNotifier on ChangeNotifier {
  /// Whether the notifier was disposed.
  @protected
  bool disposed = false;

  @override
  void notifyListeners() {
    if (!disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

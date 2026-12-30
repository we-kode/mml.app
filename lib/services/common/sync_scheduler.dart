import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Runs a synchronization with the server one at a time, delayed after
/// changes and again after failures. Errors are not shown.
class SyncScheduler {
  /// Time a setting must stay unchanged before it is applied on the server.
  static const Duration settingDelay = Duration(seconds: 30);

  /// Time to wait after a local change before sending it.
  static const Duration changeDelay = Duration(seconds: 5);

  /// Times to wait before the next attempts after failures.
  static const List<Duration> retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];

  static const Duration _tooManyRequestsDelay = Duration(seconds: 60);

  final Future<void> Function() _synchronize;

  bool _running = false;
  bool _again = false;
  bool _unsupported = false;
  int _failures = 0;
  Timer? _timer;

  /// Initializes the scheduler of a synchronization.
  SyncScheduler(this._synchronize);

  /// Synchronizes now. A running synchronization is repeated instead. Nothing
  /// happens anymore, once the server answered, that it does not know the
  /// endpoint.
  Future<void> run() async {
    if (_unsupported) {
      return;
    }

    if (_running) {
      _again = true;
      return;
    }

    _running = true;
    _timer?.cancel();
    try {
      do {
        _again = false;
        await _synchronize();
      } while (_again);
      _failures = 0;
    } on DioException catch (e) {
      _handleError(e);
    } catch (_) {
      _retry();
    } finally {
      _running = false;
    }
  }

  /// Repeats the running synchronization, e.g. because the data on the server
  /// changed meanwhile.
  void repeat() => _again = true;

  /// Synchronizes after the [delay], because something changed on this
  /// device.
  void changed([Duration delay = changeDelay]) {
    _failures = 0;
    _schedule(delay);
  }

  /// Returns whether a setting changed at [changedAt] has to stay unchanged
  /// for longer. Then the synchronization runs again after this time.
  bool postpone(DateTime changedAt) {
    final wait = changedAt.add(settingDelay).difference(DateTime.now());
    if (wait <= Duration.zero) {
      return false;
    }

    _schedule(wait);
    return true;
  }

  void _handleError(DioException e) {
    if (e.isNotFound) {
      _unsupported = true;
    } else if (e.response?.statusCode == HttpStatus.tooManyRequests) {
      final seconds = int.tryParse(
        e.response?.headers.value('retry-after') ?? '',
      );
      _schedule(
        seconds == null ? _tooManyRequestsDelay : Duration(seconds: seconds),
      );
    } else {
      _retry();
    }
  }

  void _retry() {
    if (_failures < retryDelays.length) {
      _schedule(retryDelays[_failures++]);
    }
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, run);
  }
}

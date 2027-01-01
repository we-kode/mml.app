import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mml_app/models/client/client_approval.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/common/messenger.dart';

/// View model of the screen, which waits until an admin approves the new
/// registration.
class ApprovalViewModel extends ChangeNotifier {
  /// Route of the waiting screen.
  static const String route = '/approval';

  /// Time between two requests at the beginning.
  static const Duration interval = Duration(seconds: 3);

  /// Time between two requests after [slowDownAfter].
  static const Duration slowInterval = Duration(seconds: 15);

  /// Time, after which the server is asked less often.
  static const Duration slowDownAfter = Duration(minutes: 2);

  final Future<ClientApproval> Function() _load;

  final Future<void> Function() _open;

  final Future<void> Function({bool automatic}) _remove;

  final void Function() _showRejected;

  Timer? _timer;

  Duration _waited = Duration.zero;

  bool _checking = false;

  bool _finished = false;

  bool _paused = false;

  /// Code the admin compares or enters, or null if none is used.
  String? code;

  /// Whether the server could not be reached with the last request.
  bool isOffline = false;

  /// Initializes the view model. The functions can be replaced in tests.
  ApprovalViewModel({
    Future<ClientApproval> Function()? load,
    Future<void> Function()? open,
    Future<void> Function({bool automatic})? remove,
    void Function()? showRejected,
  }) : _load = load ?? ClientService.getInstance().loadApproval,
       _open = open ?? ClientService.getInstance().openApp,
       _remove =
           remove ??
           (({automatic = false}) => ClientService.getInstance()
               .removeRegistration(automatic: automatic)),
       _showRejected =
           showRejected ??
           (() {
             final messenger = MessengerService.getInstance();
             messenger.showMessage(messenger.registrationRejected);
           });

  /// Asks the server at once and repeats it, while the screen is visible.
  Future<void> resume() {
    _paused = false;
    return check();
  }

  /// Stops asking the server, while the app is in the background.
  void pause() {
    _paused = true;
    _timer?.cancel();
  }

  /// Asks the server for the approval. Goes on, if it is approved, and
  /// returns to the registration, if it is rejected.
  @visibleForTesting
  Future<void> check() async {
    if (_checking || _finished) {
      return;
    }

    _checking = true;
    _timer?.cancel();
    try {
      final approval = await _load();
      if (_finished) {
        return;
      }

      isOffline = false;
      code = approval.code;
      if (!approval.isRegistered) {
        _finished = true;
        _showRejected();
        await _remove(automatic: true);
        return;
      }

      if (approval.isApproved) {
        _finished = true;
        await _open();
        return;
      }
    } catch (_) {
      isOffline = true;
    } finally {
      _checking = false;
    }

    if (!_finished) {
      notifyListeners();
      if (!_paused) {
        final wait = _waited < slowDownAfter ? interval : slowInterval;
        _waited += wait;
        _timer = Timer(wait, check);
      }
    }
  }

  /// Removes the registration on request of the user.
  Future<void> cancel() async {
    _finished = true;
    _timer?.cancel();
    await _remove();
  }

  @override
  void dispose() {
    _finished = true;
    _timer?.cancel();
    super.dispose();
  }
}

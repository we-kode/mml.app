import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';

/// Observer, which tells whether the waiting screen is in the foreground.
class ApprovalObserver extends StatefulWidget {
  /// Called, when the app comes to the foreground.
  final VoidCallback onResume;

  /// Called, when the app goes to the background.
  final VoidCallback onPause;

  /// Initializes the observer.
  const ApprovalObserver({
    super.key,
    required this.onResume,
    required this.onPause,
  });

  @override
  ApprovalObserverState createState() => ApprovalObserverState();
}

/// State of the [ApprovalObserver].
class ApprovalObserverState extends ForegroundObserverState<ApprovalObserver> {
  @override
  void onForeground() => widget.onResume();

  @override
  void onBackground() => widget.onPause();
}

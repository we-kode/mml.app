import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';
import 'package:mml_app/services/client/online_status.dart';

/// Observer, which tells the [OnlineStatusService] whether the app is in the
/// foreground.
class OnlineStatusObserver extends StatefulWidget {
  /// Initializes the observer.
  const OnlineStatusObserver({super.key});

  @override
  OnlineStatusObserverState createState() => OnlineStatusObserverState();
}

/// State of the [OnlineStatusObserver].
class OnlineStatusObserverState
    extends ForegroundObserverState<OnlineStatusObserver> {
  @override
  void onForeground() => OnlineStatusService.getInstance().setForeground(true);

  @override
  void onBackground() => OnlineStatusService.getInstance().setForeground(false);

  @override
  void dispose() {
    onBackground();
    super.dispose();
  }
}

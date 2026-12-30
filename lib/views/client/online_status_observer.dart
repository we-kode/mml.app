import 'package:material_ui/material_ui.dart';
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
class OnlineStatusObserverState extends State<OnlineStatusObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    OnlineStatusService.getInstance().setForeground(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    OnlineStatusService.getInstance().setForeground(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      OnlineStatusService.getInstance().setForeground(true);
    } else if (state != AppLifecycleState.inactive) {
      OnlineStatusService.getInstance().setForeground(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

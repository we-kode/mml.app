import 'package:material_ui/material_ui.dart';

/// State of an invisible widget, which works whenever the app comes to the
/// foreground, also when it starts.
abstract class ForegroundObserverState<T extends StatefulWidget>
    extends State<T>
    with WidgetsBindingObserver {
  /// Called on start and whenever the app comes back to the foreground.
  void onForeground();

  /// Called when the app leaves the foreground.
  void onBackground() {}

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    onForeground();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      onForeground();
    } else if (state != AppLifecycleState.inactive) {
      onBackground();
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

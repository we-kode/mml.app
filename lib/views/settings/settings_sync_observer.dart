import 'package:material_ui/material_ui.dart';
import 'package:mml_app/services/settings/settings_sync.dart';

/// Observer, which synchronizes the personal settings with the server on start and resume.
class SettingsSyncObserver extends StatefulWidget {
  /// Initializes the observer.
  const SettingsSyncObserver({super.key});

  @override
  SettingsSyncObserverState createState() => SettingsSyncObserverState();
}

/// State of the [SettingsSyncObserver].
class SettingsSyncObserverState extends State<SettingsSyncObserver>
    with WidgetsBindingObserver {
  final SettingsSyncService _sync = SettingsSyncService.getInstance();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sync.start();
    _sync.sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _sync.sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

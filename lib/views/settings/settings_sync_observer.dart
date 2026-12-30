import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';
import 'package:mml_app/services/settings/settings_sync.dart';

/// Observer, which synchronizes the personal settings with the server on start and resume.
class SettingsSyncObserver extends StatefulWidget {
  /// Initializes the observer.
  const SettingsSyncObserver({super.key});

  @override
  SettingsSyncObserverState createState() => SettingsSyncObserverState();
}

/// State of the [SettingsSyncObserver].
class SettingsSyncObserverState
    extends ForegroundObserverState<SettingsSyncObserver> {
  final SettingsSyncService _sync = SettingsSyncService.getInstance();

  @override
  void initState() {
    _sync.start();
    super.initState();
  }

  @override
  void onForeground() => _sync.sync();
}

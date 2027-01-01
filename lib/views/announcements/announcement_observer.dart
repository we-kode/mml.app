import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';
import 'package:mml_app/services/announcements/announcements.dart';

/// Observer, which reloads the announcements on start and whenever the app
/// comes back to the foreground.
class AnnouncementObserver extends StatefulWidget {
  /// Initializes the observer.
  const AnnouncementObserver({super.key});

  @override
  AnnouncementObserverState createState() => AnnouncementObserverState();
}

/// State of the [AnnouncementObserver].
class AnnouncementObserverState
    extends ForegroundObserverState<AnnouncementObserver> {
  @override
  void onForeground() => AnnouncementService.getInstance().refresh();
}

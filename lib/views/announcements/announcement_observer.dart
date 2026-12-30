import 'package:material_ui/material_ui.dart';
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
class AnnouncementObserverState extends State<AnnouncementObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AnnouncementService.getInstance().refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AnnouncementService.getInstance().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

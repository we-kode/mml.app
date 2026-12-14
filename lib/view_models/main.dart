import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/filter_app_bar.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/playback_resume.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/share_link.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/view_models/settings.dart';

/// View model for the main screen.
class MainViewModel extends ChangeNotifier with InitOnce {
  /// Route of the main screen.
  static const String route = '/main';

  // App-Bar of the main view.
  static FilterAppBar? appBar;

  /// Index of the currently selected route.
  int _selectedIndex = 0;

  /// Router service used for navigation in the app.
  final RouterService _routerService = RouterService.getInstance();

  /// Items of the navigation bar in the current locale.
  List<NavigationDestination> get navItems {
    final items = {
      RecordsViewModel.route: NavigationDestination(
        icon: const Icon(Symbols.music_note),
        selectedIcon: const Icon(Symbols.music_note, fill: 1),
        label: locales.records,
      ),
      PlaylistViewModel.route: NavigationDestination(
        icon: const Icon(Symbols.playlist_play),
        selectedIcon: const Icon(Symbols.playlist_play, fill: 1),
        label: locales.playlist,
      ),
      LivestreamsViewModel.route: NavigationDestination(
        icon: const Icon(Symbols.sensors),
        selectedIcon: const Icon(Symbols.sensors, fill: 1),
        label: locales.livestreams,
      ),
      SettingsViewModel.route: NavigationDestination(
        icon: const Icon(Symbols.settings),
        selectedIcon: const Icon(Symbols.settings, fill: 1),
        label: locales.settings,
      ),
    };
    return [for (final route in _routes) items[route]!];
  }

  /// Root routes.
  final _routes = [
    RecordsViewModel.route,
    PlaylistViewModel.route,
    LivestreamsViewModel.route,
    SettingsViewModel.route,
  ];

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    final showLivestreams = (await LivestreamService.getInstance().get(
      null,
      null,
      null,
    )).isNotEmpty;
    if (!showLivestreams) {
      _routerService.initRootRoutes(showLivestreams);
      _routes.removeWhere((element) => element == LivestreamsViewModel.route);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLinkOrResume());
    ShareService.getInstance().refresh();
    return true;
  }

  /// Opens the share link the app was started with or continues the last
  /// playback, if enabled.
  Future<void> _openLinkOrResume() async {
    try {
      if (!await ShareLinkService.getInstance().ready()) {
        await PlaybackResumeService.getInstance().restore();
      }
    } catch (_) {
      // Neither a link nor the last playback may break the start of the app.
    }
  }

  /// Pops the nested route.
  Future<bool> popNestedRoute(BuildContext context) async {
    final navigationState = appBar?.navigationState;
    if (navigationState?.path != null) {
      navigationState!.returnPressed();
      return false;
    }

    return !await _routerService.popNestedRoute();
  }

  /// Sets the actual screens [index] as selected.
  set selectedIndex(int index) {
    _selectedIndex = index;

    Future.microtask(() {
      notifyListeners();
    });
  }

  /// Returns index of the actual selected page.
  int get selectedIndex {
    return _selectedIndex;
  }

  /// Loads the selected page of the navigation.
  void loadPage(int index) async {
    var route = _routes.elementAt(index);
    await _routerService.pushNestedRoute(route);
  }
}

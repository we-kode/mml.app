import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/filter_app_bar.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/playback_resume.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/transcript.dart';
import 'package:mml_app/services/share_link.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/view_models/settings.dart';

/// View model for the main screen.
class MainViewModel extends ChangeNotifier
    with InitOnce, WidgetsBindingObserver {
  /// Route of the main screen.
  static const String route = '/main';

  // App-Bar of the main view.
  static FilterAppBar? appBar;

  /// Time after which the livestreams are asked for again, while the server
  /// could not be reached.
  static const Duration livestreamsRetry = Duration(seconds: 30);

  /// Name of the shown nested route.
  String _selectedRoute = RecordsViewModel.route;

  /// Whether the navigation contains the livestreams.
  bool _showLivestreams = false;

  /// Asks the server, whether it offers livestreams. Returns null, if the
  /// server could not be reached.
  final Future<bool?> Function() _checkLivestreams;

  /// Returns, whether the server offered livestreams the last time.
  final Future<bool> Function() _lastLivestreams;

  Timer? _retry;

  bool _disposed = false;

  /// Initializes the view model. The livestream functions can be replaced
  /// in tests.
  MainViewModel({
    Future<bool?> Function()? checkLivestreams,
    Future<bool> Function()? lastLivestreams,
  }) : _checkLivestreams =
           checkLivestreams ?? LivestreamService.getInstance().hasLivestreams,
       _lastLivestreams =
           lastLivestreams ??
           LivestreamService.getInstance().lastHasLivestreams;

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
  List<String> get _routes => [
    RecordsViewModel.route,
    PlaylistViewModel.route,
    if (_showLivestreams) LivestreamsViewModel.route,
    SettingsViewModel.route,
  ];

  /// Whether the navigation contains the livestreams.
  bool get showLivestreams => _showLivestreams;

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) async {
    _setLivestreams(await _lastLivestreams());
    WidgetsBinding.instance.addObserver(this);
    unawaited(refreshLivestreams());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLinkOrResume());
    ShareService.getInstance().refresh();
    TranscriptService.getInstance().refresh();
    return true;
  }

  /// Asks the server, whether it offers livestreams, and updates the
  /// navigation. Asks again after [livestreamsRetry], while the server can
  /// not be reached.
  Future<void> refreshLivestreams() async {
    _retry?.cancel();
    _retry = null;
    final available = await _checkLivestreams();
    if (_disposed) {
      return;
    }

    if (available == null) {
      _retry = Timer(livestreamsRetry, refreshLivestreams);
      return;
    }

    if (available != _showLivestreams) {
      _setLivestreams(available);
      notifyListeners();
    }
  }

  void _setLivestreams(bool show) {
    _showLivestreams = show;
    _routerService.initRootRoutes(show);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(refreshLivestreams());
    } else if (state == AppLifecycleState.paused) {
      _retry?.cancel();
      _retry = null;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _retry?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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

  /// Sets the nested [route], which is shown, as selected.
  set selectedRoute(String? route) {
    _selectedRoute = route ?? '';

    Future.microtask(() {
      if (!_disposed) {
        notifyListeners();
      }
    });
  }

  /// Returns index of the actual selected page.
  int get selectedIndex => _routerService.getRootRoute(_selectedRoute);

  /// Loads the selected page of the navigation.
  void loadPage(int index) async {
    var route = _routes.elementAt(index);
    await _routerService.pushNestedRoute(route);
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/common/profile_tile.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/player/playback_resume.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/services/records/transcript.dart';
import 'package:mml_app/services/share/share_link.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/types/common/storage_key.dart';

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

  /// Returns the name of the registered user.
  final Future<String?> Function() _loadName;

  /// Initials of the registered user shown in the navigation.
  String _initials = '';

  Timer? _retry;

  bool _disposed = false;

  /// Initializes the view model. The livestream functions and the loading
  /// of the name can be replaced in tests.
  MainViewModel({
    Future<bool?> Function()? checkLivestreams,
    Future<bool> Function()? lastLivestreams,
    Future<String?> Function()? loadName,
  }) : _loadName =
           loadName ??
           (() =>
               SecureStorageService.getInstance().get(StorageKey.clientName)),
       _checkLivestreams =
           checkLivestreams ?? LivestreamService.getInstance().hasLivestreams,
       _lastLivestreams =
           lastLivestreams ??
           LivestreamService.getInstance().lastHasLivestreams;

  /// Router service used for navigation in the app.
  final RouterService _routerService = RouterService.getInstance();

  /// Returns the page of the [settings] for the navigator of the pages.
  Route<dynamic>? pageRoute(RouteSettings settings) =>
      _routerService.getNestedRoutes(args: settings.arguments)[settings.name];

  /// Items of the navigation bar in the current locale. Only the icons are
  /// shown, the label is their tooltip.
  List<NavigationDestination> get navItems => [
    for (final (icon, selected, label) in _destinations)
      NavigationDestination(
        icon: icon,
        selectedIcon: selected,
        label: label,
        tooltip: label,
      ),
  ];

  /// Items of the navigation rail in the current locale.
  List<NavigationRailDestination> get railItems => [
    for (final (icon, selected, label) in _destinations)
      NavigationRailDestination(
        icon: Tooltip(message: label, child: icon),
        selectedIcon: Tooltip(message: label, child: selected),
        label: Text(label),
      ),
  ];

  // icon, selected icon and label of each root route; the settings are
  // reached with the avatar showing the initials of the user
  List<(Widget, Widget, String)> get _destinations {
    final avatar = CircleAvatar(
      radius: WkdSpace.s4 * 0.875,
      child: _initials.isEmpty
          ? const Icon(Symbols.person, size: WkdSpace.s4, fill: 1)
          : Text(_initials, style: const TextStyle(fontSize: WkdSpace.s3)),
    );
    final items = {
      RecordsViewModel.route: (
        const Icon(Symbols.music_note),
        const Icon(Symbols.music_note, fill: 1),
        locales.records,
      ),
      PlaylistViewModel.route: (
        const Icon(Symbols.playlist_play),
        const Icon(Symbols.playlist_play, fill: 1),
        locales.playlist,
      ),
      LivestreamsViewModel.route: (
        const Icon(Symbols.sensors),
        const Icon(Symbols.sensors, fill: 1),
        locales.livestreams,
      ),
      SettingsViewModel.route: (avatar, avatar, locales.profile),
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
    unawaited(_loadInitials());
    WidgetsBinding.instance.addObserver(this);
    unawaited(refreshLivestreams());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openLinkOrResume());
    unawaited(PrivacyConsentService.getInstance().send());
    ShareService.getInstance().refresh();
    TranscriptService.getInstance().refresh();
    return true;
  }

  Future<void> _loadInitials() async {
    try {
      final initials = ProfileTile.initials(await _loadName() ?? '');
      if (!_disposed && initials != _initials) {
        _initials = initials;
        notifyListeners();
      }
    } catch (_) {
      // without the name the avatar shows the icon of a person
    }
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
      unawaited(PrivacyConsentService.getInstance().send());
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

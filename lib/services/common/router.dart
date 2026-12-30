import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/services/share/share_link.dart';
import 'package:mml_app/services/records/transcript.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/arguments/playlists.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/models/share/share_action.dart';
import 'package:mml_app/view_models/settings/client_data.dart';
import 'package:mml_app/view_models/settings/faq.dart';
import 'package:mml_app/view_models/client/intro.dart';
import 'package:mml_app/view_models/settings/license.dart';
import 'package:mml_app/view_models/settings/licenses_overview.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/settings/log.dart';
import 'package:mml_app/view_models/main/main.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:mml_app/view_models/client/register.dart';
import 'package:mml_app/view_models/client/server_connection.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/theme/wkd_fade_through.dart';
import 'package:mml_app/views/settings/client_data.dart';
import 'package:mml_app/views/settings/faq.dart';
import 'package:mml_app/views/client/intro.dart';
import 'package:mml_app/views/settings/license.dart';
import 'package:mml_app/views/settings/licenses_overview.dart';
import 'package:mml_app/views/livestreams/overview.dart';
import 'package:mml_app/views/main/main.dart';
import 'package:mml_app/views/playlists/overview.dart';
import 'package:mml_app/views/records/overview.dart';
import 'package:mml_app/views/client/privacy_consent.dart';
import 'package:mml_app/views/client/register.dart';
import 'package:mml_app/views/client/server_connection.dart';
import 'package:mml_app/views/settings/settings.dart';
import 'package:mml_app/views/settings/share_links.dart';
import 'package:mml_app/views/settings/share_settings.dart';

/// Service that holds all routing information of the navigators of the app.
class RouterService {
  /// Instance of the router service.
  static final RouterService _instance = RouterService._();

  /// GlobalKey of the state of the main navigator.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  /// Private constructor of the service.
  RouterService._() {
    initRootRoutes(true);
  }

  /// Returns the singleton instance of the [RouterService].
  static RouterService getInstance() {
    return _instance;
  }

  /// Maps routes and subroutes to their root route.
  final Map<String, int> _rootRoutes = {};

  /// Routes of the main navigator.
  Map<String, Widget Function(BuildContext)> get routes {
    return {
      IntroViewModel.route: (context) => const IntroScreen(),
      RegisterViewModel.route: (context) => const RegisterScreen(),
      PrivacyConsentViewModel.route: (context) => const PrivacyConsentScreen(),
      MainViewModel.route: (context) => const MainScreen(),
    };
  }

  /// Name of the initial route for the main navigation.
  String get initialRoute {
    return IntroViewModel.route;
  }

  /// Returns the app bar of the route of the page in the [context], so a
  /// page below the current one keeps its own bar, when it is built again,
  /// e.g. after the language changed.
  static FilterAppBar? barOf(BuildContext context) =>
      switch (ModalRoute.settingsOf(context)?.arguments) {
        NavigationArguments(:final appBar) => appBar,
        _ => null,
      };

  // A page opened from another one, shown at once on a surface of its own,
  // so the ink of the page below does not shine through.
  static PageRouteBuilder _subroute(
    String name,
    Object? args,
    WidgetBuilder builder,
  ) => PageRouteBuilder(
    settings: RouteSettings(name: name, arguments: args),
    pageBuilder: (context, _, _) => builder(context),
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, _, _, child) =>
        Material(color: Theme.of(context).colorScheme.surface, child: child),
  );

  /// Routes of the nested navigator.
  Map<String, PageRouteBuilder> getNestedRoutes({Object? args}) {
    return {
      RecordsViewModel.route: PageRouteBuilder(
        settings: RouteSettings(
          name: RecordsViewModel.route,
          arguments: NavigationArguments(
            FilterAppBar(
              title: 'records',
              listAction: SelectedItemsAction(const Icon(Symbols.star_outline)),
              shareAction: ShareAction(),
              enableFilter: true,
              searchHintOf: (locales) =>
                  TranscriptService.getInstance().supported.value
                  ? locales.searchTranscriptHint
                  : locales.search,
              onShareLink: (context) =>
                  ShareLinkService.getInstance().shareSearch(context),
              shareLinkVisible: ShareLinkService.getInstance().searchShareable,
            ),
          ),
        ),
        pageBuilder: (context, animation1, animation2) {
          return RecordsScreen(appBar: barOf(context));
        },
        transitionDuration: wkdFadeThroughDuration,
        reverseTransitionDuration: wkdFadeThroughDuration,
        transitionsBuilder: wkdFadeThrough,
      ),
      PlaylistViewModel.route: PageRouteBuilder(
        settings: RouteSettings(
          name: PlaylistViewModel.route,
          arguments: PlaylistArguments(
            appBar: FilterAppBar(
              title: (args is PlaylistArguments) && args.playlist != null
                  ? args.playlist!.name!
                  : 'playlist',
              enableBack: (args is PlaylistArguments) && args.playlist != null,
              enableFilter: true,
              listAction: SelectedItemsAction(
                const Icon(Symbols.delete),
                reload: true,
              ),
              exportAction: ExportAction(),
            ),
          ),
        ),
        pageBuilder: (context, animation1, animation2) {
          return PlaylistScreen(
            appBar: barOf(context),
            playlistId: (args is PlaylistArguments) ? args.playlist?.id : null,
          );
        },
        transitionDuration: wkdFadeThroughDuration,
        reverseTransitionDuration: wkdFadeThroughDuration,
        transitionsBuilder: wkdFadeThrough,
      ),
      LivestreamsViewModel.route: PageRouteBuilder(
        settings: RouteSettings(
          name: LivestreamsViewModel.route,
          arguments: NavigationArguments(
            FilterAppBar(title: 'livestreams', enableFilter: true),
          ),
        ),
        pageBuilder: (context, animation1, animation2) {
          return LivestreamScreen(appBar: barOf(context));
        },
        transitionDuration: wkdFadeThroughDuration,
        reverseTransitionDuration: wkdFadeThroughDuration,
        transitionsBuilder: wkdFadeThrough,
      ),
      SettingsViewModel.route: PageRouteBuilder(
        settings: RouteSettings(
          name: SettingsViewModel.route,
          arguments: NavigationArguments(
            FilterAppBar(title: 'settings', enableFilter: true),
          ),
        ),
        pageBuilder: (context, animation1, animation2) {
          return SettingsScreen(appBar: barOf(context));
        },
        transitionDuration: wkdFadeThroughDuration,
        reverseTransitionDuration: wkdFadeThroughDuration,
        transitionsBuilder: wkdFadeThrough,
      ),
      ServerConnectionViewModel.route: _subroute(
        ServerConnectionViewModel.route,
        args,
        (_) => const ServerConnectionScreen(),
      ),
      LicensesOverviewViewModel.route: _subroute(
        LicensesOverviewViewModel.route,
        args,
        (_) => const LicensesOverviewScreen(),
      ),
      LicenseViewModel.route: _subroute(
        LicenseViewModel.route,
        args,
        (_) => LicenseScreen(
          license: args is SubrouteArguments
              ? args.arg as String
              : args as String,
        ),
      ),
      ClientDataViewModel.route: _subroute(
        ClientDataViewModel.route,
        args,
        (_) => const ClientDataScreen(),
      ),
      SettingsViewModel.shareSettingsRoute: _subroute(
        SettingsViewModel.shareSettingsRoute,
        args,
        (_) => const ShareSettingsScreen(),
      ),
      SettingsViewModel.shareLinksRoute: _subroute(
        SettingsViewModel.shareLinksRoute,
        args,
        (_) => const ShareLinksScreen(),
      ),
      FAQViewModel.route: _subroute(
        FAQViewModel.route,
        args,
        (_) => const FAQScreen(),
      ),
    };
  }

  /// Replaces the complete route history stack with the route with the passed
  /// [name].
  Future pushReplacementNamed(String name) async {
    navigatorKey.currentState!.popUntil((route) => route.isFirst);
    await navigatorKey.currentState!.pushReplacementNamed(name);
  }

  /// Pops the latest route of the nested navigator.
  Future<bool> popNestedRoute() async {
    return await _getNestedNavigatorState()!.maybePop();
  }

  /// Pushes the route with the passed [name] and [arguments] to the nested
  /// navigator.
  Future pushNestedRoute(String name, {Object? arguments}) async {
    await _getNestedNavigatorState()!.pushNamed(name, arguments: arguments);
  }

  BuildContext? getCurrentContext() {
    return _getNestedNavigatorState()?.context;
  }

  /// Returns the state of the nested navigator, by searching from the outer
  /// navigator.
  NavigatorState? _getNestedNavigatorState({Element? element}) {
    if (element?.widget is Navigator) {
      return (element as StatefulElement).state as NavigatorState;
    } else if (element == null) {
      NavigatorState? state;

      navigatorKey.currentContext!.visitChildElements((e) {
        state ??= _getNestedNavigatorState(element: e);
      });

      return state;
    }

    NavigatorState? state;

    element.visitChildElements((e) {
      state ??= _getNestedNavigatorState(element: e);
    });

    return state;
  }

  /// Returns the root route index.
  int getRootRoute(String route) {
    return _rootRoutes[route] ?? _rootRoutes.values.reduce(max);
  }

  /// Maps the routes to the navigation elements, which contain the livestreams
  /// only if [showLivestreams] is true.
  void initRootRoutes(bool showLivestreams) {
    final settings = showLivestreams ? 3 : 2;
    _rootRoutes
      ..clear()
      ..addAll({
        RecordsViewModel.route: 0,
        PlaylistViewModel.route: 1,
        if (showLivestreams) LivestreamsViewModel.route: 2,
        SettingsViewModel.route: settings,
        ServerConnectionViewModel.route: settings,
        LicensesOverviewViewModel.route: settings,
        LicenseViewModel.route: settings,
        FAQViewModel.route: settings,
        ClientDataViewModel.route: settings,
        LogViewModel.route: settings,
      });
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/player/mini_player_slot.dart';
import 'package:mml_app/theme/wkd_breakpoint.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/view_models/main.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/views/announcement_observer.dart';
import 'package:mml_app/views/online_status_observer.dart';
import 'package:mml_app/views/playlists/favorite_sync_observer.dart';
import 'package:mml_app/views/playlists/import_observer.dart';
import 'package:mml_app/views/settings/settings_sync_observer.dart';
import 'package:provider/provider.dart';

/// Main screen.
class MainScreen extends StatelessWidget {
  /// Initializes the instance.
  const MainScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MainViewModel>(
      create: (context) => MainViewModel(),
      builder: (context, _) {
        var vm = Provider.of<MainViewModel>(context, listen: false);
        return AsyncContent<bool>(
          load: () => vm.init(context),
          builder: (context, _) {
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (pop, result) async {
                vm.popNestedRoute(context);
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final rail = constraints.maxWidth >= WkdBreakpoint.medium;
                  return Scaffold(
                    body: SafeArea(
                      child: Row(
                        children: [
                          if (rail)
                            Consumer<MainViewModel>(
                              builder: (context, vm, _) => NavigationRail(
                                selectedIndex: vm.selectedIndex,
                                onDestinationSelected: (index) =>
                                    _select(vm, index),
                                destinations: vm.railItems,
                              ),
                            ),
                          Expanded(
                            child: Column(
                              children: [
                                // the root lists hide the bar, while their
                                // search at the top names the screen
                                Consumer<MainViewModel>(
                                  // each screen's bar keeps its own state,
                                  // so an open search stays on its screen
                                  builder: (context, vm, _) => KeyedSubtree(
                                    key: ObjectKey(MainViewModel.appBar),
                                    child:
                                        MainViewModel.appBar ??
                                        const SizedBox.shrink(),
                                  ),
                                ),
                                const AnnouncementObserver(),
                                const OnlineStatusObserver(),
                                const ImportObserver(),
                                const FavoriteSyncObserver(),
                                const SettingsSyncObserver(),
                                Expanded(
                                  // Keeps the route barriers from hiding the
                                  // rail and the banners from screen readers.
                                  child: Semantics(
                                    container: true,
                                    child: Navigator(
                                      initialRoute: RecordsViewModel.route,
                                      observers: [NestedRouteObserver(vm: vm)],
                                      onGenerateRoute: (settings) {
                                        return RouterService.getInstance()
                                            .getNestedRoutes(
                                              args: settings.arguments,
                                            )[settings.name];
                                      },
                                    ),
                                  ),
                                ),
                                const MiniPlayerSlot(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    bottomNavigationBar: rail
                        ? null
                        : Consumer<MainViewModel>(
                            builder: (context, vm, _) => NavigationBar(
                              selectedIndex: vm.selectedIndex,
                              onDestinationSelected: (index) =>
                                  _select(vm, index),
                              destinations: vm.navItems,
                            ),
                          ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// opens the root route at the index, unless it is shown
void _select(MainViewModel vm, int index) {
  if (index != vm.selectedIndex) {
    vm.loadPage(index);
  }
}

/// Route observer of the nested navigator, which shows the app bar of the
/// current route, also after going back, and updates the selected route.
class NestedRouteObserver extends RouteObserver<PageRoute> {
  /// Main view model used to update the selected index.
  MainViewModel vm;

  /// Initializes the observer.
  NestedRouteObserver({required this.vm});

  // bars of the subroutes, so going back shows the bar of the route again
  final Expando<FilterAppBar> _subrouteBars = Expando();

  FilterAppBar? _barOf(Route<dynamic> route) =>
      switch (route.settings.arguments) {
        NavigationArguments(:final appBar) => appBar,
        SubrouteArguments(:final titleOf) =>
          _subrouteBars[route] ??= FilterAppBar(
            title: MainViewModel.appBar?.title ?? '',
            titleOf: titleOf ?? MainViewModel.appBar?.titleOf,
            enableBack: true,
          ),
        _ => null,
      };

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);

    MainViewModel.appBar = _barOf(route) ?? MainViewModel.appBar;
    vm.selectedRoute = route.settings.name;
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    vm.selectedRoute = newRoute?.settings.name;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      MainViewModel.appBar = _barOf(previousRoute) ?? MainViewModel.appBar;
    }
    vm.selectedRoute = previousRoute?.settings.name;
  }
}

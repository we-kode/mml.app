import 'package:material_ui/material_ui.dart';
import 'package:mml_app/arguments/navigation_arguments.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/components/filter_app_bar.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/view_models/main.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/views/announcement_observer.dart';
import 'package:mml_app/views/online_status_observer.dart';
import 'package:mml_app/views/playlists/favorite_sync_observer.dart';
import 'package:mml_app/views/playlists/import_observer.dart';
import 'package:mml_app/views/settings_sync_observer.dart';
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
        return FutureBuilder(
          future: vm.init(context),
          builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (pop, result) async {
                vm.popNestedRoute(context);
              },
              child: Scaffold(
                appBar: PreferredSize(
                  preferredSize: const Size.fromHeight(kToolbarHeight),
                  child: Consumer<MainViewModel>(
                    builder: (context, vm, _) {
                      return MainViewModel.appBar ?? Container();
                    },
                  ),
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      const AnnouncementObserver(),
                      const OnlineStatusObserver(),
                      const ImportObserver(),
                      const FavoriteSyncObserver(),
                      const SettingsSyncObserver(),
                      Expanded(
                        child: Navigator(
                          initialRoute: RecordsViewModel.route,
                          observers: [_NestedRouteObserver(vm: vm)],
                          onGenerateRoute: (settings) {
                            return RouterService.getInstance().getNestedRoutes(
                              args: settings.arguments,
                            )[settings.name];
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: Consumer<MainViewModel>(
                  builder: (context, vm, _) {
                    return NavigationBar(
                      height: 64,
                      labelBehavior:
                          NavigationDestinationLabelBehavior.alwaysHide,
                      selectedIndex: vm.selectedIndex,
                      onDestinationSelected: (index) {
                        if (index == vm.selectedIndex) {
                          return;
                        }
                        vm.loadPage(index);
                      },
                      destinations: vm.navItems,
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Route observer used to pop routes in the nested navigator.
class _NestedRouteObserver extends RouteObserver<PageRoute> {
  /// Main view model used to update the selected index.
  MainViewModel vm;

  /// Initializes the observer.
  _NestedRouteObserver({required this.vm});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);

    if (route.settings.arguments is NavigationArguments) {
      MainViewModel.appBar =
          (route.settings.arguments as NavigationArguments).appBar;
    } else if (route.settings.arguments is SubrouteArguments) {
      MainViewModel.appBar = FilterAppBar(
        title: MainViewModel.appBar?.title ?? '',
        enableBack: true,
      );
    }

    vm.selectedIndex = getSelectedIndex(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    vm.selectedIndex = getSelectedIndex(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute?.settings.arguments is NavigationArguments) {
      MainViewModel.appBar =
          (previousRoute?.settings.arguments as NavigationArguments).appBar;
    }
    vm.selectedIndex = getSelectedIndex(previousRoute);
  }

  /// Returns the selected index for the bottom navigation bar based on the
  /// passed [route] index in the nested route list.
  int getSelectedIndex(Route? route) {
    return RouterService.getInstance().getRootRoute(route?.settings.name ?? "");
  }
}

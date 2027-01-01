import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/view_models/main/main.dart';

void main() {
  setUp(() => RouterService.getInstance().initRootRoutes(false));

  tearDown(() {
    MainViewModel.appBar = null;
    RouterService.getInstance().initRootRoutes(true);
  });

  testWidgets('back leaves the opened folder first', (tester) async {
    final appBar = FilterAppBar(title: 'Records');
    appBar.navigationState.path = 'Folder';
    MainViewModel.appBar = appBar;
    await tester.pumpWidget(const SizedBox());

    final popped = await MainViewModel().popNestedRoute(
      tester.element(find.byType(SizedBox)),
    );

    expect(popped, isFalse);
    expect(appBar.navigationState.returnClicked, isTrue);
  });

  testWidgets('shows the livestreams once the server is reachable again', (
    tester,
  ) async {
    final answers = <bool?>[null, true];
    final vm = MainViewModel(
      checkLivestreams: () async => answers.removeAt(0),
      lastLivestreams: () async => false,
    );
    vm.selectedRoute = SettingsViewModel.route;

    await vm.refreshLivestreams();
    expect(vm.showLivestreams, isFalse);
    expect(vm.selectedIndex, 2);

    await tester.pump(MainViewModel.livestreamsRetry);
    await tester.pump();

    expect(vm.showLivestreams, isTrue);
    expect(vm.selectedIndex, 3);
    expect(
      RouterService.getInstance().getRootRoute(LivestreamsViewModel.route),
      2,
    );
    vm.dispose();
  });

  testWidgets('hides the livestreams, when the server has none', (
    tester,
  ) async {
    final answers = <bool?>[true, false];
    final vm = MainViewModel(
      checkLivestreams: () async => answers.removeAt(0),
      lastLivestreams: () async => true,
    );
    vm.selectedRoute = SettingsViewModel.route;

    await vm.refreshLivestreams();
    expect(vm.selectedIndex, 3);
    await vm.refreshLivestreams();
    await tester.pump();

    expect(vm.showLivestreams, isFalse);
    expect(vm.selectedIndex, 2);
    vm.dispose();
  });

  testWidgets('keeps the livestreams without connection', (tester) async {
    final answers = <bool?>[true, null];
    final vm = MainViewModel(
      checkLivestreams: () async => answers.removeAt(0),
      lastLivestreams: () async => false,
    );

    await vm.refreshLivestreams();
    await vm.refreshLivestreams();
    await tester.pump();

    expect(vm.showLivestreams, isTrue);
    vm.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';

class _Observer extends StatefulWidget {
  final List<String> calls;

  const _Observer(this.calls);

  @override
  State<_Observer> createState() => _ObserverState();
}

class _ObserverState extends ForegroundObserverState<_Observer> {
  @override
  void onForeground() => widget.calls.add('foreground');

  @override
  void onBackground() => widget.calls.add('background');
}

void main() {
  testWidgets('follows the app to the background and back', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(_Observer(calls));
    expect(calls, ['foreground']);

    // a dialog of the system does not leave the foreground
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(calls, ['foreground']);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(calls, ['foreground', 'background']);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(calls, ['foreground', 'background', 'foreground']);

    await tester.pumpWidget(const SizedBox());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(calls, hasLength(3));
  });
}

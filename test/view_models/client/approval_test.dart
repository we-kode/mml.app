import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/client/client_approval.dart';
import 'package:mml_app/view_models/client/approval.dart';

void main() {
  const waiting = ClientApproval(
    isRegistered: true,
    isApproved: false,
    code: '0427',
  );
  const approved = ClientApproval(isRegistered: true, isApproved: true);
  late ClientApproval? answer;
  late List<String> calls;

  ApprovalViewModel create() {
    calls = [];
    final vm = ApprovalViewModel(
      load: () async {
        calls.add('load');
        return answer ?? (throw Exception('offline'));
      },
      open: () async => calls.add('open'),
      remove: ({automatic = false}) async => calls.add('remove $automatic'),
      showRejected: () => calls.add('rejected'),
    );
    addTearDown(vm.dispose);
    return vm;
  }

  testWidgets('waits, shows the code and opens the app once', (tester) async {
    answer = waiting;
    final vm = create();
    await vm.resume();
    expect(vm.code, '0427');
    expect(calls, ['load']);

    answer = null;
    await tester.pump(ApprovalViewModel.interval);
    expect(vm.isOffline, isTrue);

    answer = approved;
    await tester.pump(ApprovalViewModel.interval);
    expect(vm.isOffline, isFalse);
    expect(calls, ['load', 'load', 'load', 'open']);

    await vm.resume();
    await tester.pump(ApprovalViewModel.slowInterval);
    expect(calls.last, 'open');
  });

  testWidgets('returns to the registration, if it is rejected', (_) async {
    answer = const ClientApproval(isRegistered: false, isApproved: true);

    await create().resume();

    expect(calls, ['load', 'rejected', 'remove true']);
  });

  testWidgets('asks nothing in the background and less often later', (
    tester,
  ) async {
    answer = waiting;
    final vm = create();
    await vm.resume();
    vm.pause();
    await tester.pump(ApprovalViewModel.slowInterval);
    expect(calls, hasLength(1));

    await vm.resume();
    for (
      var waited = Duration.zero;
      waited < ApprovalViewModel.slowDownAfter;
      waited += ApprovalViewModel.interval
    ) {
      await tester.pump(ApprovalViewModel.interval);
    }
    final asked = calls.length;
    await tester.pump(ApprovalViewModel.interval);
    expect(calls, hasLength(asked));
    await tester.pump(ApprovalViewModel.slowInterval);
    expect(calls, hasLength(asked + 1));
    vm.pause();
  });

  test('older servers approve every registration', () {
    final approval = ClientApproval.fromJson({
      'registered': true,
      'serverName': null,
    });

    expect(approval.isRegistered && approval.isApproved, isTrue);
    expect(approval.code, isNull);
  });
}

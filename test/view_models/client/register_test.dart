import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/view_models/client/intro.dart';
import 'package:mml_app/view_models/client/register.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keeps the values of an unreadable storage', () async {
    const channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      throw PlatformException(code: 'Exception encountered');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(await RegisterViewModel().hasRegistration(), isFalse);
    expect(await IntroViewModel().skipIntro(), isTrue);
    expect(calls, everyElement('read'));
  });

  test(
    'removes the registration, when the server does not know the client',
    () async {
      var removed = 0;
      final vm = RegisterViewModel(
        isRegistered: () async => false,
        removeRegistration: () async => removed++,
      );

      await vm.verifyRegistration();

      expect(removed, 1);
    },
  );

  test('keeps the registration, when the server knows the client', () async {
    var removed = 0;
    final vm = RegisterViewModel(
      isRegistered: () async => true,
      removeRegistration: () async => removed++,
    );

    await vm.verifyRegistration();

    expect(removed, 0);
  });

  test('keeps the registration without connection', () async {
    var removed = 0;
    final vm = RegisterViewModel(
      isRegistered: () => throw Exception(),
      removeRegistration: () async => removed++,
    );

    await vm.verifyRegistration();

    expect(removed, 0);
  });

  test('goes on only with a first and a last name', () {
    final vm = RegisterViewModel(
      isRegistered: () async => true,
      removeRegistration: () async {},
    );
    var changes = 0;
    vm.addListener(() => changes++);

    expect(vm.canSaveName, isFalse);
    vm.firstName = 'Anna';
    expect(vm.canSaveName, isFalse);
    vm.lastName = '  ';
    expect(vm.canSaveName, isFalse);
    vm.lastName = 'Muster';
    expect(vm.canSaveName, isTrue);
    expect(changes, 3);
  });

  test('keeps the names without spaces at the start and the end', () {
    final vm = RegisterViewModel(
      isRegistered: () async => true,
      removeRegistration: () async {},
    );

    vm.firstName = ' Anna Maria ';
    vm.lastName = 'Muster ';

    expect(vm.firstName, 'Anna Maria');
    expect(vm.lastName, 'Muster');
  });
}

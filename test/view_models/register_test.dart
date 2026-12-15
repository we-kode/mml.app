import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/view_models/register.dart';

void main() {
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
}

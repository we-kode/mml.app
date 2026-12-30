import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/client/online_status.dart';
import 'package:mml_app/services/common/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<bool?> sent;
  late Object? error;
  late OnlineStatusService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    sent = [];
    error = null;
    service = OnlineStatusService.test((listening) async {
      if (error != null) throw error!;
      sent.add(listening);
    }, SecureStorageService.getInstance());
  });

  tearDown(() => service.setForeground(false));

  test('sends heartbeats while in the foreground or listening', () async {
    await service.setForeground(true);
    await service.setListening(true);
    await service.setForeground(false);
    expect(service.isActive, isTrue);

    await service.setListening(false);

    expect(sent, [false, true, null]);
    expect(service.isActive, isFalse);
  });

  test('hiding the status ends it at once and sends nothing more', () async {
    await service.setForeground(true);
    await service.setEnabled(false);
    await service.setListening(true);

    expect(sent, [false, null]);
    expect(await service.isEnabled(), isFalse);
  });

  test('stops if the server does not support the online status', () async {
    final options = RequestOptions();
    error = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );
    await service.setForeground(true);
    error = null;
    await service.setListening(true);

    expect(sent, isEmpty);
    expect(service.isActive, isFalse);
  });
}

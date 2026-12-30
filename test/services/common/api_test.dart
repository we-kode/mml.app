import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Adapter, which fails the first [failures] requests with errors of [type].
class _Adapter implements HttpClientAdapter {
  final DioExceptionType type;
  final int failures;
  int calls = 0;

  _Adapter(this.type, this.failures);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (calls <= failures) {
      throw DioException(requestOptions: options, type: type);
    }

    return ResponseBody.fromString('ok', 200);
  }

  @override
  void close({bool force = false}) {}
}

/// Adapter, which refuses the first request as unauthorized.
class _UnauthorizedAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromBytes([1, 2, 3], requests.length == 1 ? 401 : 200);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final silent = Options(
    method: 'GET',
    extra: {ApiService.silentErrorsKey: true},
  );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'example.com',
    });
  });

  test('retries a request once after a connection error', () async {
    final adapter = _Adapter(DioExceptionType.connectionError, 1);

    final response = await ApiService.withAdapter(adapter)
        .request<String>('/records', options: silent);

    expect(response.data, 'ok');
    expect(adapter.calls, 2);
  });

  test('retries a request once after a connection timeout', () async {
    final adapter = _Adapter(DioExceptionType.connectionTimeout, 1);

    final response = await ApiService.withAdapter(adapter)
        .request<String>('/records', options: silent);

    expect(response.data, 'ok');
    expect(adapter.calls, 2);
  });

  test('fails after the retry failed too', () async {
    final adapter = _Adapter(DioExceptionType.connectionError, 2);

    await expectLater(
      ApiService.withAdapter(adapter).request('/records', options: silent),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
    expect(adapter.calls, 2);
  });

  test('retries a marked POST request once after a connection error', () async {
    final adapter = _Adapter(DioExceptionType.connectionError, 1);

    final response = await ApiService.withAdapter(adapter).request<String>(
      '/records',
      options: Options(
        method: 'POST',
        extra: {ApiService.silentErrorsKey: true, ApiService.retryKey: true},
      ),
    );

    expect(response.data, 'ok');
    expect(adapter.calls, 2);
  });

  test('does not retry an unmarked POST request', () async {
    final adapter = _Adapter(DioExceptionType.connectionError, 1);

    await expectLater(
      ApiService.withAdapter(adapter).request(
        '/records',
        options: Options(
          method: 'POST',
          extra: {ApiService.silentErrorsKey: true},
        ),
      ),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('does not retry a request after a receive timeout', () async {
    final adapter = _Adapter(DioExceptionType.receiveTimeout, 1);

    await expectLater(
      ApiService.withAdapter(adapter).request('/records', options: silent),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls, 1);
  });

  test('repeats the same request with a refreshed token', () async {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'example.com',
      StorageKey.clientId.key: 'id',
      StorageKey.clientSecret.key: 'secret',
      StorageKey.accessToken.key: 'token',
    });
    final adapter = _UnauthorizedAdapter();
    var refreshes = 0;

    final response =
        await ApiService.withAdapter(
          adapter,
          refreshToken: () async => refreshes++,
        ).request<List<int>>(
          '/cover',
          options: Options(
            responseType: ResponseType.bytes,
            receiveTimeout: Duration.zero,
            extra: {ApiService.silentErrorsKey: true},
          ),
        );

    expect(response.data, [1, 2, 3]);
    expect(refreshes, 1);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.receiveTimeout, Duration.zero);
    expect(adapter.requests.last.extra[ApiService.silentErrorsKey], isTrue);
  });
}

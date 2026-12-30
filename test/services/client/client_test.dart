import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Adapter, which answers requests to known urls and fails for all others.
class _Adapter implements HttpClientAdapter {
  final Map<String, (int, Object)> routes;
  final List<RequestOptions> requests = [];

  _Adapter(this.routes);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final route = routes[options.uri.toString()];
    if (route == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'unreachable',
      );
    }

    return ResponseBody.fromString(
      jsonEncode(route.$2),
      route.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const oldServer = 'old.example.com:5050';
  const newServer = 'new.example.com';
  const tokenUrl = 'https://$newServer/api/v1.0/identity/connect/token';
  const clientUrl = 'https://$newServer/api/v2.0/identity/client/';
  final storage = SecureStorageService.getInstance();

  Future<String> sign(String message, String privateKey) async => 'signature';

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: oldServer,
      StorageKey.appKey.key: 'appKey',
      StorageKey.clientId.key: 'clientId',
      StorageKey.clientSecret.key: 'clientSecret',
      StorageKey.rsaPrivate.key: 'private',
      StorageKey.accessToken.key: 'oldToken',
    });
  });

  Future<void> expectKept() async {
    expect(await storage.get(StorageKey.serverName), oldServer);
    expect(await storage.get(StorageKey.accessToken), 'oldToken');
    expect(await storage.get(StorageKey.clientId), 'clientId');
    expect(await storage.get(StorageKey.clientSecret), 'clientSecret');
  }

  test('concurrent token refreshes share one request', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final service = ClientService.getInstance();

    final first = service.refreshToken();
    final second = service.refreshToken();
    expect(identical(first, second), isTrue);

    await first.catchError((_) {});
    expect(
      identical(service.refreshToken()..catchError((_) {}), first),
      isFalse,
    );
  });

  test('passes on a refused token request without a JSON body', () async {
    final service = ClientService.withMoveAdapter(_Adapter({}), sign);

    // the test environment answers every request with an empty body
    await expectLater(service.refreshToken(), throwsA(isA<DioException>()));
    await expectKept();
  });

  test('only an expiring token is refreshed before a stream', () async {
    var refreshes = 0;
    final service = ClientService.withMoveAdapter(_Adapter({}), (_, _) async {
      refreshes++;
      throw ArgumentError('no request');
    });

    service.accessTokenExpiresAt = DateTime.now().add(
      ClientService.tokenMargin * 2,
    );
    await service.ensureToken();
    expect(refreshes, 0);

    for (final expiresAt in [null, DateTime.now()]) {
      service.accessTokenExpiresAt = expiresAt;
      await expectLater(service.ensureToken(), throwsArgumentError);
    }
    expect(refreshes, 2);
  });

  test('keeps the registration, if the token request fails locally', () async {
    final service = ClientService.withMoveAdapter(
      _Adapter({}),
      (message, privateKey) async => throw ArgumentError('unreadable key'),
    );

    await expectLater(service.refreshToken(), throwsArgumentError);
    await expectKept();
  });

  test(
    'checks the registration without error handling with the versioned url',
    () async {
      final adapter = _Adapter({
        'https://$oldServer/api/v2.0/identity/client/': (
          200,
          {'registered': true, 'serverName': oldServer},
        ),
      });

      final registered = await ClientService.withMoveAdapter(
        adapter,
        sign,
      ).isClientRegistered(handleErrors: false);

      expect(registered, isTrue);
      expect(adapter.requests.single.headers['App-Key'], 'appKey');
    },
  );

  group('moving to another server', () {
    test('moves, if the client is registered on the new server', () async {
      final adapter = _Adapter({
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': true, 'serverName': newServer}),
      });

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      expect(await storage.get(StorageKey.serverName), newServer);
      expect(await storage.get(StorageKey.accessToken), 'newToken');
      expect(adapter.requests.first.headers['App-Key'], 'appKey');
      expect(adapter.requests.first.data['code_challenge'], 'signature');
      expect(adapter.requests.last.headers['Authorization'], 'Bearer newToken');
    });

    test(
      'keeps the registration, if the new server rejects the client',
      () async {
        final adapter = _Adapter({
          tokenUrl: (401, {'error': 'unauthorized'}),
        });

        await ClientService.withMoveAdapter(
          adapter,
          sign,
        ).moveServer(newServer);

        await expectKept();
      },
    );

    test('keeps the server, if the client is not registered there', () async {
      final adapter = _Adapter({
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': false, 'serverName': newServer}),
      });

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      await expectKept();
    });

    test('keeps the server, if the new server announces another one', () async {
      final adapter = _Adapter({
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': true}),
      });

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      await expectKept();
    });

    test('keeps the server, if the new server is not reachable', () async {
      final adapter = _Adapter({});

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      await expectKept();
      expect(adapter.requests, hasLength(1));
    });

    for (final invalid in [
      'https://$newServer',
      '$newServer/api',
      '$newServer:443',
      'user@$newServer',
      '$newServer?x=1',
      '',
    ]) {
      test('sends no request to the invalid server name "$invalid"', () async {
        final adapter = _Adapter({});

        await ClientService.withMoveAdapter(adapter, sign).moveServer(invalid);

        await expectKept();
        expect(adapter.requests, isEmpty);
      });
    }

    test('sends no request, if the server did not change', () async {
      final adapter = _Adapter({});

      await ClientService.withMoveAdapter(
        adapter,
        sign,
      ).moveServer(oldServer.toUpperCase());

      await expectKept();
      expect(adapter.requests, isEmpty);
    });
  });
}

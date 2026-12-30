import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/view_models/client/approval.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:mml_app/view_models/main/main.dart';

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
  const nonceUrl = 'https://$newServer/api/v2.0/identity/client/nonce';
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

  group('changing the server', () {
    test('uses the new server only after it accepted the client', () async {
      final adapter = _Adapter({
        nonceUrl: (200, {'nonce': 'n1'}),
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': true}),
      });
      String? signed;

      final changed = await ClientService.withMoveAdapter(adapter, (
        message,
        _,
      ) async {
        signed = message;
        return 'signature';
      }).changeServer(newServer, 'newKey');

      expect(changed, isTrue);
      expect(
        signed,
        '{"grant_type":"client_credentials","client_id":"clientId",'
        '"client_secret":"clientSecret","client_nonce":"n1"}',
      );
      expect(await storage.get(StorageKey.serverName), newServer);
      expect(await storage.get(StorageKey.appKey), 'newKey');
      expect(await storage.get(StorageKey.accessToken), 'newToken');
      expect(
        adapter.requests.map((r) => '${r.headers['Authorization']}'),
        everyElement(isNot(contains('oldToken'))),
      );
    });

    test('works with a server without nonces', () async {
      final adapter = _Adapter({
        nonceUrl: (404, {}),
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': true}),
      });
      String? signed;

      await ClientService.withMoveAdapter(adapter, (message, _) async {
        signed = message;
        return 'signature';
      }).changeServer(newServer, 'newKey');

      expect(
        signed,
        '{"grant_type":"client_credentials","client_id":"clientId",'
        '"client_secret":"clientSecret"}',
      );
      expect(
        (adapter.requests[1].data as Map).containsKey('client_nonce'),
        isFalse,
      );
    });

    for (final (name, routes) in [
      ('is not reachable', <String, (int, Object)>{}),
      (
        'rejects the client',
        {
          nonceUrl: (200, {'nonce': 'n1'}),
          tokenUrl: (401, {}),
        },
      ),
      (
        'refuses the nonce twice',
        {
          nonceUrl: (200, {'nonce': 'n1'}),
          tokenUrl: (400, {'error': 'invalid_nonce'}),
        },
      ),
      (
        'does not know the client',
        {
          nonceUrl: (404, {}),
          tokenUrl: (200, {'access_token': 'newToken'}),
          clientUrl: (200, {'registered': false}),
        },
      ),
    ]) {
      test('keeps the connection, if the new server $name', () async {
        final service = ClientService.withMoveAdapter(_Adapter(routes), sign);

        expect(await service.changeServer(newServer, 'newKey'), isFalse);

        await expectKept();
        expect(await storage.get(StorageKey.appKey), 'appKey');
      });
    }
  });

  group('approval of a new registration', () {
    const url = 'https://$oldServer/api/v2.0/identity/client/';

    Future<bool> waitsAfter(Map<String, Object?> answer) async {
      await storage.setFlag(StorageKey.awaitingApproval, true);
      final service = ClientService.withMoveAdapter(
        _Adapter({url: (200, answer)}),
        sign,
      )..accessTokenExpiresAt = DateTime.now().add(const Duration(hours: 1));
      await service.loadApproval();
      return storage.getFlag(StorageKey.awaitingApproval);
    }

    test('is awaited until an admin approves it', () async {
      expect(await waitsAfter({'registered': true, 'approved': false}), isTrue);
      expect(await waitsAfter({'registered': true, 'approved': true}), isFalse);
    });

    test('is not awaited with older servers', () async {
      expect(await waitsAfter({'registered': true}), isFalse);
    });

    test('comes before the privacy consent and the records', () async {
      final service = ClientService.getInstance();

      await storage.setFlag(StorageKey.awaitingApproval, true);
      expect(await service.nextRoute(), ApprovalViewModel.route);

      await storage.delete(StorageKey.awaitingApproval);
      expect(await service.nextRoute(), PrivacyConsentViewModel.route);

      await storage.setJson(StorageKey.privacyConsent, {
        'version': PrivacyConsentService.version,
      });
      expect(await service.nextRoute(), MainViewModel.route);
    });

    test('is not awaited by devices registered before', () async {
      expect(await storage.getFlag(StorageKey.awaitingApproval), isFalse);
    });
  });

  test('stores the key of the current server for later changes', () async {
    final adapter = _Adapter({
      'https://$oldServer/api/v2.0/identity/client/': (
        200,
        {'registered': true, 'connectionKey': 'publicKey'},
      ),
    });

    await ClientService.withMoveAdapter(
      adapter,
      sign,
    ).isClientRegistered(handleErrors: false);

    expect(await storage.get(StorageKey.connectionKey), 'publicKey');
  });

  group('moving to another server', () {
    test('moves, if the client is registered on the new server', () async {
      final adapter = _Adapter({
        nonceUrl: (200, {'nonce': 'n1'}),
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': true, 'serverName': newServer}),
      });

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      expect(await storage.get(StorageKey.serverName), newServer);
      expect(await storage.get(StorageKey.accessToken), 'newToken');
      expect(adapter.requests.first.headers['App-Key'], 'appKey');
      expect(adapter.requests[1].data['code_challenge'], 'signature');
      expect(adapter.requests[1].data['client_nonce'], 'n1');
      expect(adapter.requests.last.headers['Authorization'], 'Bearer newToken');
    });

    test(
      'keeps the registration, if the new server rejects the client',
      () async {
        final adapter = _Adapter({
          nonceUrl: (404, {}),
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
        nonceUrl: (404, {}),
        tokenUrl: (200, {'access_token': 'newToken'}),
        clientUrl: (200, {'registered': false, 'serverName': newServer}),
      });

      await ClientService.withMoveAdapter(adapter, sign).moveServer(newServer);

      await expectKept();
    });

    test('keeps the server, if the new server announces another one', () async {
      final adapter = _Adapter({
        nonceUrl: (404, {}),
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

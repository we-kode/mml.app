import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/client/client_approval.dart';
import 'package:mml_app/models/client/client_registration.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/db/db.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/client/privacy_consent.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/util/rsa.dart';
import 'package:mml_app/view_models/client/approval.dart';
import 'package:mml_app/view_models/client/register.dart';
import 'package:mml_app/view_models/main/main.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that handles the client data of the server.
class ClientService {
  /// Instance of the client service.
  static final ClientService _instance = ClientService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Instance of the [SecureStorageService] to handle data in the secure
  /// storage.
  final SecureStorageService _storage = SecureStorageService.getInstance();

  /// Instance of the [MessengerService] used to show messages to the user.
  final MessengerService _messenger = MessengerService.getInstance();

  /// Validity an access token needs at least to open a stream.
  static const Duration tokenMargin = Duration(seconds: 30);

  /// The running refresh of the access token or null.
  Future<void>? _refresh;

  /// Time the access token refreshed last expires, null until the first
  /// refresh of this app start.
  DateTime? accessTokenExpiresAt;

  /// The running move to another server or null.
  Future<void>? _move;

  /// Adapter used to send the requests while moving to another server and
  /// while checking the registration without error handling or null for the
  /// default adapter.
  final HttpClientAdapter? _moveAdapter;

  /// Signs the [message] with the [privateKey] of the client.
  final Future<String> Function(String message, String privateKey) _sign;

  /// Private constructor of the service.
  ClientService._([
    this._moveAdapter,
    Future<String> Function(String message, String privateKey)? sign,
  ]) : _sign = sign ?? Rsa.sign;

  /// Creates a service, that sends the requests of [moveServer] and of
  /// [isClientRegistered] without error handling with the [adapter] and signs
  /// token requests with [sign].
  @visibleForTesting
  factory ClientService.withMoveAdapter(
    HttpClientAdapter adapter,
    Future<String> Function(String message, String privateKey) sign,
  ) {
    return ClientService._(adapter, sign);
  }

  /// Returns the singleton instance of the [ClientService].
  static ClientService getInstance() {
    return _instance;
  }

  /// Tries to register.
  ///
  /// If the register is successfully the returned data gets persisted to the
  /// secure storage.
  Future register(
    ClientRegistration clientRegistration,
    String name,
    String deviceIdentifier,
  ) async {
    await _storage.set(StorageKey.appKey, clientRegistration.appKey);
    await _storage.set(StorageKey.serverName, clientRegistration.endpoint);

    var publicKey = await _storage.get(StorageKey.rsaPublic);

    var response = await _apiService.post(
      '/identity/client/register/${clientRegistration.token}',
      data: {
        'base64PublicKey': (publicKey ?? '')
            .replaceAll('-----BEGIN RSA PUBLIC KEY-----', '')
            .replaceAll('-----END RSA PUBLIC KEY-----', '')
            .replaceAll('\n', ''),
        'displayName': name,
        'deviceIdentifier': deviceIdentifier,
        'showsCode': true,
      },
    );

    if (response.statusCode == HttpStatus.ok) {
      await _storage.set(StorageKey.clientId, response.data?['clientId']);
      await _storage.set(
        StorageKey.clientSecret,
        response.data?['clientSecret'],
      );
      await _storage.set(StorageKey.clientName, name);
      await _storage.setFlag(StorageKey.awaitingApproval, true);

      await refreshToken();
      try {
        await loadApproval();
      } on DioException {
        // The waiting screen asks again.
      }
    }
  }

  /// Asks the server, whether an admin approved the registration. Forgets,
  /// that the approval is awaited, as soon as it is approved.
  Future<ClientApproval> loadApproval() async {
    await ensureToken();
    final dio = Dio();
    _apiService.initDio(dio, false);
    if (_moveAdapter != null) {
      dio.httpClientAdapter = _moveAdapter;
    }

    final approval = ClientApproval.fromJson(
      (await dio.get('/v2.0/identity/client/')).data,
    );
    if (approval.isRegistered && approval.isApproved) {
      await _storage.delete(StorageKey.awaitingApproval);
    }
    return approval;
  }

  /// Opens the next screen of a registered client, see [nextRoute].
  Future<void> openApp() async =>
      RouterService.getInstance().pushReplacementNamed(await nextRoute());

  /// Returns the route of the waiting screen, until an admin approved the
  /// registration, then of the privacy consent, until the user answered it,
  /// and then of the records.
  @visibleForTesting
  Future<String> nextRoute() async {
    if (await _storage.getFlag(StorageKey.awaitingApproval)) {
      return ApprovalViewModel.route;
    }

    return await PrivacyConsentService.getInstance().isAnswered()
        ? MainViewModel.route
        : PrivacyConsentViewModel.route;
  }

  /// Tries to remove the registration of the current client.
  ///
  /// If an error occurs and the remove process was not called [automatic] due
  /// to an unauthorized error the error will be shown. Otherwise the removal
  /// process is finished by removing the data from the storage and redirecting
  /// to registration screen.
  Future removeRegistration({bool automatic = false}) async {
    var successful = false;
    var message = "";

    try {
      var dio = Dio();
      _apiService.initDio(dio, false);

      var response = await dio.post(
        '/v1.0/identity/client/removeRegistration',
        data: {},
      );

      successful = response.statusCode == HttpStatus.ok;
    } catch (e) {
      successful = e is DioException;

      if (e is! DioException) {
        message = _messenger.unexpectedError(
          FlutterErrorDetails(exception: e).summary.toDescription(),
        );
      }
    }

    if (successful || automatic) {
      await FileService.getInstance().clear();
      await DBService.getInstance().clean();
      await _storage.clearTokens();
      await RouterService.getInstance().pushReplacementNamed(
        RegisterViewModel.route,
      );
    } else {
      _messenger.showMessage(message);
    }
  }

  /// Returns a boolean that indicates whether the client is registered.
  ///
  /// Moves the client in the background with [moveServer], if the server
  /// announces another server name, and stores the key, with which the server
  /// signs its connection settings.
  Future<bool> isClientRegistered({bool handleErrors = true}) async {
    Response response;

    const url = '/identity/client/';

    if (handleErrors) {
      response = await _apiService.get(url);
    } else {
      var dio = Dio();
      _apiService.initDio(dio, false);
      if (_moveAdapter != null) {
        dio.httpClientAdapter = _moveAdapter;
      }

      response = await dio.get('/v2.0$url');
    }

    final connectionKey = response.data['connectionKey'];
    if (connectionKey is String &&
        connectionKey != await _storage.get(StorageKey.connectionKey)) {
      await _storage.set(StorageKey.connectionKey, connectionKey);
    }

    final serverName = response.data['serverName'];
    if (serverName is String && serverName.isNotEmpty) {
      unawaited(moveServer(serverName));
    }

    return response.data['registered'];
  }

  /// Moves the client to the server [serverName] in the format host[:port].
  ///
  /// The client is moved only, if [serverName] is a host with an optional
  /// port, the client is registered on [serverName] and the
  /// server announces the same server name. Otherwise or on any error the
  /// current server is kept, so the client never loses its registration.
  /// Concurrent calls wait for the same move.
  Future<void> moveServer(String serverName) {
    return _move ??= _moveServer(serverName).whenComplete(() => _move = null);
  }

  Future<void> _moveServer(String serverName) async {
    final current = await _storage.get(StorageKey.serverName);
    if (current == null ||
        !_isServerName(serverName) ||
        _isSameServer(current, serverName)) {
      return;
    }

    try {
      final appKey = await _storage.get(StorageKey.appKey);
      final (token, announced) = await _signIn(serverName, appKey);
      if (token == null ||
          announced is! String ||
          !_isSameServer(announced, serverName)) {
        return;
      }

      // The secure storage must not be written concurrently and the server
      // must not have been changed in the meantime, e.g. by scanning new
      // connection settings.
      await _refresh;
      final now = await _storage.get(StorageKey.serverName);
      if (now == null || !_isSameServer(now, current)) {
        return;
      }

      await _storage.set(StorageKey.accessToken, token);
      await _storage.set(StorageKey.serverName, serverName);
    } catch (_) {
      // Keep the current server and try again on the next start.
    }
  }

  /// Changes the server to [serverName] with the [appKey] and returns whether
  /// it was changed.
  ///
  /// The current connection is kept, if the client is not registered on the
  /// new server or on any error. The new server never receives the current
  /// access token.
  Future<bool> changeServer(String serverName, String appKey) async {
    final uri = Uri.tryParse('https://$serverName');
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return false;
    }

    try {
      final (token, _) = await _signIn(serverName, appKey);
      if (token == null) {
        return false;
      }

      // The secure storage must not be written concurrently.
      await _move;
      await _refresh?.catchError((_) {});
      await _storage.set(StorageKey.accessToken, token);
      await _storage.set(StorageKey.appKey, appKey);
      await _storage.set(StorageKey.serverName, serverName);
      accessTokenExpiresAt = null;
      return true;
    } on DioException {
      return false;
    }
  }

  /// Signs in on the server [serverName] without storing anything. Returns the
  /// access token, or null if the client is not registered there, and the
  /// server name the server announces.
  Future<(String?, Object?)> _signIn(String serverName, String? appKey) async {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://$serverName/api/',
        connectTimeout: ApiService.connectTimeout,
        sendTimeout: ApiService.transferTimeout,
        receiveTimeout: ApiService.transferTimeout,
        headers: {'App-Key': ?appKey},
      ),
    );
    if (_moveAdapter != null) {
      dio.httpClientAdapter = _moveAdapter;
    }

    final token = (await _requestToken(dio)).data?['access_token'];
    if (token is! String || token.isEmpty) {
      return (null, null);
    }

    final data = (await dio.get(
      '/v2.0/identity/client/',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    )).data;
    return data is Map && data['registered'] == true
        ? (token, data['serverName'])
        : (null, null);
  }

  bool _isSameServer(String a, String b) => a.toLowerCase() == b.toLowerCase();

  bool _isServerName(String value) {
    final uri = Uri.tryParse('https://$value');
    return uri != null &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        uri.path.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        _isSameServer(uri.authority, value);
  }

  Future<Response<Map>> _requestToken(Dio dio) async {
    try {
      return await _sendTokenRequest(dio, await _loadNonce(dio));
    } on DioException catch (e) {
      // The nonce expired or the server was restarted in between.
      final data = e.response?.data;
      if (data is Map && data['error'] == 'invalid_nonce') {
        return _sendTokenRequest(dio, await _loadNonce(dio));
      }
      rethrow;
    }
  }

  /// Loads a nonce to sign, so the request can not be sent again by others.
  /// Returns null, if the server does not support it.
  Future<String?> _loadNonce(Dio dio) async {
    try {
      final data = (await dio.get('/v2.0/identity/client/nonce')).data;
      return data is Map ? data['nonce'] as String? : null;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null ||
          status == HttpStatus.tooManyRequests ||
          status >= HttpStatus.internalServerError) {
        rethrow;
      }
      return null;
    }
  }

  Future<Response<Map>> _sendTokenRequest(Dio dio, String? nonce) async {
    var clientId = await _storage.get(StorageKey.clientId);
    var clientSecret = await _storage.get(StorageKey.clientSecret);
    var rsaPrivate = await _storage.get(StorageKey.rsaPrivate);

    var data = {
      'grant_type': 'client_credentials',
      'client_id': clientId,
      'client_secret': clientSecret,
      'client_nonce': ?nonce,
    };
    data['code_challenge'] = await _sign(
      '{"grant_type":"client_credentials","client_id":"$clientId","client_secret":"$clientSecret"${nonce == null ? '' : ',"client_nonce":"$nonce"'}}',
      rsaPrivate ?? '',
    );

    return dio.post(
      '/v1.0/identity/connect/token',
      data: data,
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  /// Refreshes the access token, if it expires within the [tokenMargin] or its
  /// expiry is not known. Streams need it, because the player itself notices
  /// an expired token only after several failed attempts.
  Future<void> ensureToken() async {
    final expiresAt = accessTokenExpiresAt;
    if (expiresAt == null ||
        expiresAt.isBefore(DateTime.now().add(tokenMargin))) {
      await refreshToken();
    }
  }

  /// Tries to refresh the current access token. Concurrent calls wait for the
  /// same refresh.
  ///
  /// If an error occurs [removeRegistration] gets called to remove the
  /// client registration.
  Future<void> refreshToken() {
    return _refresh ??= _refreshToken().whenComplete(() => _refresh = null);
  }

  // The secure storage must not be written concurrently, so only one refresh
  // runs at a time.
  Future<void> _refreshToken() async {
    var dio = Dio();
    _apiService.initDio(dio, false);

    try {
      Response<Map> response = await _requestToken(dio);

      // Store the token on successful request.
      if (response.statusCode == HttpStatus.ok) {
        await _storage.set(
          StorageKey.accessToken,
          response.data?['access_token'],
        );
        final expiresIn = response.data?['expires_in'];
        accessTokenExpiresAt = expiresIn is num
            ? DateTime.now().add(Duration(seconds: expiresIn.toInt()))
            : null;
      } else {
        _messenger.showMessage(_messenger.reRegister);
        await removeRegistration(automatic: true);
      }
    } catch (e) {
      // Rethrow the error on login page, to abort the register process
      // correctly, on local errors like unreadable credentials or on server
      // errors, so the registration is only removed if the server rejects it.
      final response = e is DioException ? e.response : null;
      final data = response?.data;
      final error = data is Map ? data['error'] : null;
      if (!(await _storage.has(StorageKey.accessToken)) ||
          (response?.statusCode != HttpStatus.unauthorized &&
              error != 'Error occurred 333')) {
        rethrow;
      }

      // Remove registration on errors
      _messenger.showMessage(_messenger.reRegister);
      await removeRegistration(automatic: true);
    }
  }
}

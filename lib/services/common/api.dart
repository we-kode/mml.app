import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that handles requests to the server by adding all necessary headers
/// and handles errors with interceptors, that can occur during requests.
class ApiService {
  /// Instance of the api service.
  static final ApiService _instance = ApiService._();

  /// [Dio] instance that is used to send request.
  final Dio _dio = Dio();

  /// Instance of the messenger service, to show messages with.
  final MessengerService _messenger = MessengerService.getInstance();

  /// Instance of the [SecureStorageService] to handle data in the secure
  /// storage.
  final SecureStorageService _store = SecureStorageService.getInstance();

  /// Key of the request option extras, which suppresses the messages of the
  /// default error handling for the request.
  static const String silentErrorsKey = 'silentErrors';

  /// Maximum time to establish a connection to the server.
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Maximum time to send a request or to receive the response of the server.
  static const Duration transferTimeout = Duration(seconds: 30);

  /// Key of the request option extras, which marks a request without side
  /// effects, that is sent once more after a connection error. GET requests
  /// are always sent once more.
  static const String retryKey = 'retry';

  static const String _retriedKey = 'retried';

  final Future<void> Function() _refreshToken;

  /// Private constructor of the service.
  ApiService._()
    : _refreshToken = (() => ClientService.getInstance().refreshToken()) {
    initDio(_dio, true);
  }

  /// Creates a service, that sends its requests with the [adapter] and
  /// refreshes the access token with [refreshToken].
  @visibleForTesting
  ApiService.withAdapter(
    HttpClientAdapter adapter, {
    Future<void> Function()? refreshToken,
  }) : _refreshToken =
           refreshToken ?? (() => ClientService.getInstance().refreshToken()) {
    initDio(_dio, true);
    _dio.httpClientAdapter = adapter;
  }

  /// Returns the singleton instance of the [ApiService].
  static ApiService getInstance() {
    return _instance;
  }

  /// Sends a request with the given parameters to the server.
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) {
    return _dio.request<T>(
      '/v$apiVersion$path',
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      options: options,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// Loads the page of the list at [path] with up to [take] items starting at
  /// [offset], which match the [filter], each read with [fromJson]. The
  /// [query] is sent too, a [data] body with other methods than GET.
  Future<ModelList> page<T extends ModelBase>(
    String path,
    T Function(Map<String, dynamic> json) fromJson, {
    String? filter,
    int? offset,
    int? take,
    String method = 'GET',
    Object? data,
    Map<String, dynamic> query = const {},
    bool retry = false,
    ListFormat? listFormat,
  }) async {
    final response = await request(
      path,
      queryParameters: {
        'filter': ?filter,
        if (offset != null) 'skip': offset.toString(),
        if (take != null) 'take': take.toString(),
        ...query,
      },
      data: data,
      options: Options(
        method: method,
        listFormat: listFormat,
        extra: {if (retry) retryKey: true},
      ),
    );
    return ModelList(
      [
        for (final item in response.data['items'])
          fromJson(item as Map<String, dynamic>),
      ],
      offset ?? 0,
      response.data['totalCount'],
    );
  }

  /// Initializes the [dio] instance with interceptors for the default handling.
  ///
  /// Adds interceptors for error handling if [addErrorHandling] is set to true.
  void initDio(Dio dio, bool addErrorHandling) {
    dio.options.connectTimeout = connectTimeout;
    dio.options.sendTimeout = transferTimeout;
    dio.options.receiveTimeout = transferTimeout;

    _addRequestOptionsInterceptor(dio);

    if (addErrorHandling) {
      _addDefaultErrorHandlerInterceptor(dio);
    }
  }

  /// Returns the headers that should be used for requests to the server.
  Future<Map<String, String>> getHeaders() async {
    Map<String, String> headers = {};

    headers['Accept-Language'] =
        AppearanceService.getInstance().language.locale?.languageCode ??
        Intl.shortLocale(Platform.localeName);

    var accessToken = await _store.get(StorageKey.accessToken);

    if (accessToken != null) {
      headers['Authorization'] = "Bearer $accessToken";
    }

    var appKey = await _store.get(StorageKey.appKey);

    if (appKey != null) {
      headers['App-Key'] = appKey;
    }

    return headers;
  }

  /// Returns the base url of the server to send requests to.
  Future<String> getBaseUrl() async {
    var serverName = await _store.get(StorageKey.serverName);

    return 'https://$serverName/api/';
  }

  /// Adds an interceptor to the [dio] instance, that adds all necessary headers
  /// to a request send with the passed instance.
  void _addRequestOptionsInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = await getBaseUrl();
          options.headers.addAll(await getHeaders());

          return handler.next(options);
        },
      ),
    );
  }

  /// Adds an interceptor to the [dio] instance, that handles errors occurred
  /// during requests send with the passed instance.
  void _addDefaultErrorHandlerInterceptor(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          var silent = e.requestOptions.extra[silentErrorsKey] == true;
          if (e.response != null) {
            var statusCode = e.response!.statusCode;
            if (statusCode == HttpStatus.unauthorized) {
              RequestOptions requestOptions = e.requestOptions;

              var hasClientId = await _store.has(StorageKey.clientId);

              var hasClientSecret = await _store.has(StorageKey.clientSecret);

              if (!hasClientId || !hasClientSecret) {
                return handler.reject(e);
              }

              await _refreshToken();

              var hasAccessToken = await _store.has(StorageKey.accessToken);

              if (!hasAccessToken) {
                return handler.reject(e);
              }

              // Retry the same request with the new token.
              try {
                return handler.resolve(await dio.fetch(requestOptions));
              } on DioException catch (retryError) {
                return handler.reject(retryError);
              }
            } else if (statusCode == HttpStatus.forbidden) {
              if (!silent) _messenger.showMessage(_messenger.forbidden);
              return handler.reject(e);
            } else if (statusCode != null &&
                statusCode >= HttpStatus.badRequest &&
                statusCode < HttpStatus.internalServerError) {
              // Client errors should be handled by the specific widget!
              return handler.reject(e);
            }
          }

          // Retries once on a new connection, e.g. after a network change.
          var request = e.requestOptions;
          var isConnectionError =
              e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout;
          if (isConnectionError &&
              (request.method == 'GET' || request.extra[retryKey] == true) &&
              request.extra[_retriedKey] != true) {
            request.extra[_retriedKey] = true;
            try {
              return handler.resolve(await dio.fetch(request));
            } on DioException catch (retryError) {
              return handler.reject(retryError);
            }
          }

          // All other errors except certificate errors!
          if (silent) {
            return handler.reject(e);
          } else if (isConnectionError || e.error is SocketException) {
            _messenger.showMessage(_messenger.notReachable);
          } else if (e.error is! HandshakeException) {
            _messenger.showMessage(_messenger.unexpectedError(e.message ?? ''));
          }

          return handler.reject(e);
        },
      ),
    );
  }
}

/// Requests with the HTTP method in their name, which all go through
/// [ApiService.request]. With `silent` the default error handling shows no
/// messages, with `retry` a request without side effects is sent once more
/// after a connection error, which GET requests always are.
extension ApiServiceRequests on ApiService {
  /// Sends a GET request, see [ApiService.request].
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    bool silent = false,
  }) => _send('GET', path, query: query, silent: silent);

  /// Sends a POST request with the [data] as json, see [ApiService.request].
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    ListFormat? listFormat,
    bool silent = false,
    bool retry = false,
  }) => _send(
    'POST',
    path,
    data: data,
    query: query,
    listFormat: listFormat,
    silent: silent,
    retry: retry,
  );

  /// Sends a PUT request with the [data] as json, see [ApiService.request].
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    bool silent = false,
  }) => _send('PUT', path, data: data, silent: silent);

  /// Sends a DELETE request, see [ApiService.request].
  Future<Response<T>> delete<T>(String path, {bool silent = false}) =>
      _send('DELETE', path, silent: silent);

  Future<Response<T>> _send<T>(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    ListFormat? listFormat,
    bool silent = false,
    bool retry = false,
  }) => request<T>(
    path,
    data: data,
    queryParameters: query,
    options: Options(
      method: method,
      contentType: data == null ? null : Headers.jsonContentType,
      listFormat: listFormat,
      extra: {ApiService.silentErrorsKey: silent, ApiService.retryKey: retry},
    ),
  );
}

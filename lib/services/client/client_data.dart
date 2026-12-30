import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mml_app/models/client/client_data_report.dart';
import 'package:mml_app/services/common/api.dart';

/// Service, which loads a copy of the personal data the server stores about
/// the client.
class ClientDataService {
  /// Instance of the service.
  static final ClientDataService _instance = ClientDataService._(
    ApiService.getInstance(),
  );

  final ApiService _apiService;

  ClientDataService._(this._apiService);

  /// Creates a service with the [api] for tests.
  ClientDataService.withApi(ApiService api) : _apiService = api;

  /// Returns the singleton instance of the [ClientDataService].
  static ClientDataService getInstance() {
    return _instance;
  }

  /// Loads the data of the identity and the media service. A part, which
  /// could not be loaded, is null. Throws the error of the identity service,
  /// if no part could be loaded, e.g. [HttpStatus.tooManyRequests].
  Future<ClientDataReport> load() async {
    Object? error;
    Future<Map<String, dynamic>?> get(String path) async {
      try {
        final response = await _apiService.request(
          path,
          options: Options(
            method: 'GET',
            extra: {ApiService.silentErrorsKey: true},
          ),
        );
        return Map<String, dynamic>.from(response.data as Map);
      } catch (e) {
        error ??= e;
        return null;
      }
    }

    final parts = await Future.wait([
      get('/identity/client/data'),
      get('/media/clientData'),
    ]);
    if (parts.every((part) => part == null)) {
      throw error!;
    }

    return ClientDataReport(identity: parts[0], media: parts[1]);
  }
}

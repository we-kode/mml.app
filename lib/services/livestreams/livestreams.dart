import 'package:dio/dio.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/models/model_list.dart';
import 'package:mml_app/services/api.dart';
import 'package:mml_app/services/group_visibility.dart';
import 'package:mml_app/services/secure_storage.dart';

class LivestreamService {
  /// Instance of the livestream service.
  static final LivestreamService _instance = LivestreamService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Capabilities of the server, whose name is [_capabilitiesServer].
  LivestreamCapabilities? _capabilities;

  /// Server, whose capabilities are known.
  String? _capabilitiesServer;

  /// Private constructor of the service.
  LivestreamService._();

  /// Returns the singleton instance of the [LivestreamService].
  static LivestreamService getInstance() {
    return _instance;
  }

  /// Loads a list of livestream items filtered by [filter] with given [offset].
  Future<ModelList> get(String? filter, int? offset, int? take) async {
    var params = <String, String?>{};

    if (filter != null) {
      params['filter'] = filter;
    }

    if (offset != null) {
      params['skip'] = offset.toString();
    }

    if (take != null) {
      params['take'] = take.toString();
    }

    try {
      final excluded = await GroupVisibilityService.getInstance()
          .hiddenGroups();
      var response = await _apiService.request(
        '/media/livestream/list',
        queryParameters: {...params, 'excludedGroups': excluded},
        options: Options(
          method: 'POST',
          listFormat: ListFormat.multi,
          extra: {ApiService.retryKey: true},
        ),
      );

      return ModelList(
        List<Livestream>.from(
          response.data['items'].map((item) => Livestream.fromJson(item)),
        ),
        offset ?? 0,
        response.data["totalCount"],
      );
    } catch (e) {
      return ModelList(List<Livestream>.empty(), offset ?? 0, 0);
    }
  }

  /// Returns whether the server offers livestreams or null, if the server
  /// could not be asked. A known answer is stored and returned by
  /// [lastHasLivestreams].
  Future<bool?> hasLivestreams() async {
    try {
      final response = await _apiService.request(
        '/media/livestream/list',
        queryParameters: {
          'take': '1',
          'excludedGroups': await GroupVisibilityService.getInstance()
              .hiddenGroups(),
        },
        options: Options(
          method: 'POST',
          listFormat: ListFormat.multi,
          extra: {ApiService.retryKey: true, ApiService.silentErrorsKey: true},
        ),
      );
      final available = (response.data['totalCount'] as int? ?? 0) > 0;
      await SecureStorageService.getInstance().set(
        SecureStorageService.showLivestreamsStorageKey,
        available.toString(),
      );
      return available;
    } catch (_) {
      return null;
    }
  }

  /// Returns whether the server offered livestreams the last time it was
  /// asked. False, if it was never asked.
  Future<bool> lastHasLivestreams() async {
    return await SecureStorageService.getInstance().get(
          SecureStorageService.showLivestreamsStorageKey,
        ) ==
        'true';
  }

  /// Returns the paths for listening in real time or null, if the server is
  /// older than 4.1.0 and only streams livestreams over http. The result is
  /// kept until another server is used. Network errors are thrown.
  Future<LivestreamCapabilities?> getCapabilities() async {
    final server = await SecureStorageService.getInstance().get(
      SecureStorageService.serverNameStorageKey,
    );
    if (_capabilitiesServer != null && _capabilitiesServer == server) {
      return _capabilities;
    }

    try {
      final response = await _apiService.request(
        '/media/livestream/capabilities',
        options: Options(
          method: 'GET',
          extra: {ApiService.retryKey: true, ApiService.silentErrorsKey: true},
        ),
      );
      _capabilities = LivestreamCapabilities.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) {
        rethrow;
      }

      _capabilities = null;
    }

    _capabilitiesServer = server;
    return _capabilities;
  }

  /// Loads stream settings of item by [id].
  Future<Livestream> getLivestream(String id) async {
    var response = await _apiService.request(
      '/media/livestream/$id',
      options: Options(method: 'GET'),
    );

    return Livestream.fromJson(response.data);
  }
}

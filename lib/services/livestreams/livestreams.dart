import 'package:dio/dio.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';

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
    try {
      final excluded = await GroupVisibilityService.getInstance()
          .hiddenGroups();
      return await _apiService.page(
        '/media/livestream/list',
        Livestream.fromJson,
        filter: filter,
        offset: offset,
        take: take,
        method: 'POST',
        query: {'excludedGroups': excluded},
        retry: true,
        listFormat: ListFormat.multi,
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
      await SecureStorageService.getInstance().setFlag(
        StorageKey.showLivestreams,
        available,
      );
      return available;
    } catch (_) {
      return null;
    }
  }

  /// Returns whether the server offered livestreams the last time it was
  /// asked. False, if it was never asked.
  Future<bool> lastHasLivestreams() async {
    return SecureStorageService.getInstance().getFlag(
      StorageKey.showLivestreams,
    );
  }

  /// Returns the paths for listening in real time or null, if the server is
  /// older than 4.1.0 and only streams livestreams over http. The result is
  /// kept until another server is used. Network errors are thrown.
  Future<LivestreamCapabilities?> getCapabilities() async {
    final server = await SecureStorageService.getInstance().get(
      StorageKey.serverName,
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

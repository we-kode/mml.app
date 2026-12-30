import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/transcript.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Service that loads the texts of records and similar records, which servers
/// with AI processing offer.
class TranscriptService {
  /// Maximum number of loaded similar records.
  static const int similarCount = 20;

  static final TranscriptService _instance = TranscriptService._();

  static const Map<String, dynamic> _silent = {
    ApiService.silentErrorsKey: true,
  };

  final ApiService _apiService;

  /// Whether the server offers texts and similar records. Similar records by
  /// title are also offered while the AI processing is disabled.
  final ValueNotifier<bool> supported = ValueNotifier(false);

  TranscriptService._([ApiService? apiService])
    : _apiService = apiService ?? ApiService.getInstance();

  /// Creates a service, that accesses the server with the [apiService].
  @visibleForTesting
  factory TranscriptService.withApi(ApiService apiService) {
    return TranscriptService._(apiService);
  }

  /// Returns the singleton instance of the [TranscriptService].
  static TranscriptService getInstance() {
    return _instance;
  }

  /// Loads whether the server offers texts and similar records. Servers
  /// without them answer with not found. The last state is kept while the
  /// server cannot be reached.
  Future<void> refresh() async {
    try {
      await _apiService.request(
        '/media/ai/status',
        options: Options(method: 'GET', extra: _silent),
      );
      supported.value = true;
    } on DioException catch (e) {
      if (e.isNotFound) {
        supported.value = false;
      }
    } catch (_) {
      // Keep the last state.
    }
  }

  /// Loads the text of the record with the [recordId] or null if it has
  /// none.
  Future<Transcript?> transcript(String recordId) async {
    try {
      var response = await _apiService.request(
        '/media/record/$recordId/transcript',
        options: Options(method: 'GET'),
      );
      return Transcript.fromJson(response.data);
    } on DioException catch (e) {
      if (e.isNotFound) {
        return null;
      }
      rethrow;
    }
  }

  /// Loads the records similar to the record with the [recordId]: versions
  /// with the same title first, then records with similar texts.
  Future<List<Record>> similar(String recordId) async {
    var response = await _apiService.request(
      '/media/record/$recordId/similar',
      queryParameters: {'take': similarCount.toString()},
      options: Options(method: 'GET'),
    );
    return [for (var item in response.data['items']) Record.fromJson(item)];
  }
}

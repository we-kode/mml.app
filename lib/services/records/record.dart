import 'package:dio/dio.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_folder.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/common/api.dart';

/// Service that handles the records data of the server.
class RecordService {
  /// Instance of the record service.
  static final RecordService _instance = RecordService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService = ApiService.getInstance();

  /// Instance of the [GroupVisibilityService], whose hidden groups are left
  /// out of the lists.
  final GroupVisibilityService _groupVisibility =
      GroupVisibilityService.getInstance();

  /// Private constructor of the service.
  RecordService._();

  /// Returns the singleton instance of the [RecordService].
  static RecordService getInstance() {
    return _instance;
  }

  /// Returns a list of records with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getRecords(
    String? filter,
    int? offset,
    int? take,
    ID3TagFilter? tagFilter,
    RecordViewSettings recordViewSettings,
  ) async {
    return _apiService.page(
      '/media/record/list',
      (json) => Record.fromJson(json)..viewSettings = recordViewSettings,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
      data: await _groupVisibility.filterBody(tagFilter),
      retry: true,
    );
  }

  /// Loads the record with the given [id] from the server.
  ///
  /// Returns the [Record] instance or null if the record was not found.
  Future<Record> getRecord(String id, {bool silent = false}) async {
    var response = await _apiService.request(
      '/media/record/$id',
      options: Options(
        method: 'GET',
        extra: {ApiService.silentErrorsKey: silent},
      ),
    );

    return Record.fromJson(response.data);
  }

  /// Returns a list of records which are part of the checksums. Errors are
  /// not shown, if [silent] is set.
  Future<ModelList> getRecordsByChecksum(
    List<String> checksums, {
    bool silent = false,
  }) async {
    var response = await _apiService.request(
      '/media/record/check',
      data: checksums,
      options: Options(
        method: 'POST',
        contentType: Headers.jsonContentType,
        extra: {ApiService.retryKey: true, ApiService.silentErrorsKey: silent},
      ),
    );

    return ModelList(
      List<Record>.from(
        response.data.map((item) {
          var rec = Record.fromJson(item);
          return rec;
        }),
      ),
      0,
      response.data.length,
    );
  }

  /// Returns a list of record folder group with the amount of [take] that match the given
  /// [filter] starting from the [offset].
  Future<ModelList> getRecordsFolder(
    String? filter,
    int? offset,
    int? take,
    ID3TagFilter subfilter,
  ) async {
    return _apiService.page(
      '/media/record/listFolder',
      RecordFolder.fromJson,
      filter: filter,
      offset: offset,
      take: take,
      method: 'POST',
      data: await _groupVisibility.filterBody(subfilter),
      retry: true,
    );
  }
}

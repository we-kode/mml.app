import 'package:dio/dio.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/extensions/common/dio_exception.dart';

/// Determines the records played before and after a record: from the server
/// in the filtered list or from the playlist of an offline record.
class PlayQueue {
  final ApiService _apiService;
  final GroupVisibilityService _groupVisibility;

  /// Creates the queue, which asks the server with the [apiService] and skips
  /// the records hidden by the [groupVisibility].
  PlayQueue([ApiService? apiService, GroupVisibilityService? groupVisibility])
    : _apiService = apiService ?? ApiService.getInstance(),
      _groupVisibility =
          groupVisibility ?? GroupVisibilityService.getInstance();

  /// Returns the record played after the [current] one or, with [reverse],
  /// before it; null at the end without [repeat] or if the server cannot be
  /// reached. With [shuffle] a random record is played next.
  Future<Record?> next(
    Record current, {
    required bool reverse,
    required bool repeat,
    required bool shuffle,
    String? filter,
    ID3TagFilter? tagFilter,
  }) async {
    if (current is LocalRecord) {
      return PlaylistDBService.getInstance().next(
        current.recordId!,
        current.playlist.id!,
        repeat: repeat,
        reverse: reverse,
        shuffle: shuffle,
      );
    }

    try {
      final response = await _apiService.request(
        '/media/stream/${reverse ? 'previous' : 'next'}/${current.recordId!}',
        queryParameters: {
          'repeat': repeat,
          'shuffle': shuffle,
          'filter': ?filter,
        },
        data: await _groupVisibility.filterBody(tagFilter),
        options: Options(method: 'POST', extra: {ApiService.retryKey: true}),
      );
      if (response.data != null) {
        return Record.fromJson(response.data);
      }
    } catch (e) {
      // Catch all errors and stop playing afterwards.
    }

    return null;
  }

  /// Returns up to [count] records, that follow the [current] one in the
  /// filtered list or playlist in the order they are played. Random records
  /// can not be predicted, so the list is empty with [shuffle].
  Future<List<Record>> upcoming(
    Record current, {
    int count = 10,
    required bool repeat,
    required bool shuffle,
    String? filter,
    ID3TagFilter? tagFilter,
  }) async {
    if (current.recordId == null || shuffle) {
      return [];
    }

    if (current is LocalRecord) {
      final records = <Record>[];
      String recordId = current.recordId!;
      while (records.length < count) {
        final next = await PlaylistDBService.getInstance().next(
          recordId,
          current.playlist.id!,
          repeat: repeat,
        );
        if (next == null ||
            next.recordId == current.recordId ||
            records.any((r) => r.recordId == next.recordId)) {
          break;
        }
        records.add(next);
        recordId = next.recordId!;
      }
      return records;
    }

    // servers before the preview answer with not found and show nothing
    final Response response;
    try {
      response = await _apiService.request(
        '/media/stream/upcoming/${current.recordId}',
        queryParameters: {'repeat': repeat, 'count': count, 'filter': ?filter},
        data: await _groupVisibility.filterBody(tagFilter),
        options: Options(
          method: 'POST',
          extra: {ApiService.silentErrorsKey: true, ApiService.retryKey: true},
        ),
      );
    } on DioException catch (e) {
      if (e.isNotFound) {
        return [];
      }
      rethrow;
    }
    return [
      for (final json in response.data as List? ?? [])
        Record.fromJson(json as Map<String, dynamic>),
    ];
  }
}

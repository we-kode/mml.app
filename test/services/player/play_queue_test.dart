import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/player/play_queue.dart';

class _Server extends Fake implements ApiService {
  Object? answer;
  final List<(String, Map<String, dynamic>?, Object?)> requests = [];

  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) async {
    requests.add((path, queryParameters, data));
    final requestOptions = RequestOptions(path: path);
    if (answer is int) {
      throw DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: answer as int,
        ),
      );
    }
    return Response<T>(requestOptions: requestOptions, data: answer as T?);
  }
}

class _Groups extends Fake implements GroupVisibilityService {
  @override
  Future<Map<String, dynamic>> filterBody(ID3TagFilter? tagFilter) async => {
    ...?tagFilter?.toJson(),
    'excludedGroups': ['g1'],
  };
}

void main() {
  final current = Record(recordId: 'r1', checksum: '');
  late _Server server;
  late PlayQueue queue;

  setUp(() {
    server = _Server();
    queue = PlayQueue(server, _Groups());
  });

  test(
    'asks the server for the previous record in the filtered list',
    () async {
      server.answer = {'recordId': 'r0', 'checksum': ''};
      final filter = ID3TagFilter()..sort = 1;

      final record = await queue.next(
        current,
        reverse: true,
        repeat: true,
        shuffle: false,
        filter: 'choir',
        tagFilter: filter,
      );

      expect(record?.recordId, 'r0');
      final (path, query, data) = server.requests.single;
      expect(path, '/media/stream/previous/r1');
      expect(query, {'repeat': true, 'shuffle': false, 'filter': 'choir'});
      expect((data as Map)['sort'], 1);
      expect(data['excludedGroups'], ['g1']);
    },
  );

  test('stops without the next record, if the server fails', () async {
    server.answer = 500;

    expect(
      await queue.next(current, reverse: false, repeat: false, shuffle: false),
      isNull,
    );
  });

  test('lists the records played next, none on old servers', () async {
    server.answer = [
      {'recordId': 'r2', 'checksum': ''},
    ];
    final next = await queue.upcoming(current, repeat: false, shuffle: false);
    expect(next.single.recordId, 'r2');
    expect(server.requests.single.$1, '/media/stream/upcoming/r1');
    expect(server.requests.single.$3, {
      'excludedGroups': ['g1'],
    });

    server.answer = 404;
    expect(await queue.upcoming(current, repeat: false, shuffle: false), []);
  });

  test('cannot predict random records', () async {
    expect(await queue.upcoming(current, repeat: false, shuffle: true), []);
    expect(server.requests, isEmpty);
  });
}

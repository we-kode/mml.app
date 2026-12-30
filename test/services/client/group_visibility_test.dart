import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/secure_storage.dart';

class _Server extends Fake implements ApiService {
  /// Answer of the server, a status code answers with an error of that status.
  Object? answer;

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

    return Response<T>(requestOptions: requestOptions, data: answer as T);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Server server;
  late GroupVisibilityService service;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = _Server();
    service = GroupVisibilityService.withDependencies(
      server,
      SecureStorageService.getInstance(),
    );
  });

  test('stores the hidden groups', () async {
    expect(await service.hiddenGroups(), isEmpty);

    await service.setHiddenGroups(['a', 'b']);
    expect(await service.hiddenGroups(), ['a', 'b']);

    await service.setHiddenGroups([]);
    expect(await service.hiddenGroups(), isEmpty);
  });

  test('loads the groups and forgets hidden groups of the past', () async {
    await service.setHiddenGroups(['a', 'gone']);
    server.answer = [
      {'id': 'a', 'name': 'Choir'},
      {'id': 'b', 'name': 'Youth'},
    ];

    final groups = await service.groups();

    expect(groups.map((g) => g.name), ['Choir', 'Youth']);
    expect(await service.hiddenGroups(), ['a']);
  });

  test('servers without the groups of the client offer none', () async {
    await service.setHiddenGroups(['a']);
    server.answer = 404;

    expect(await service.groups(), isEmpty);
    expect(await service.hiddenGroups(), ['a']);
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/client/client_data_report.dart';
import 'package:mml_app/services/client/client_data.dart';
import 'package:mml_app/services/common/api.dart';

/// Server, which answers the paths in [answers] and fails all others with
/// [status].
class _Server extends Fake implements ApiService {
  final Map<String, Map<String, dynamic>> answers;
  final int status;

  _Server(this.answers, [this.status = 500]);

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
    final answer = answers[path];
    if (answer == null) {
      throw DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: status),
      );
    }

    return Response<T>(requestOptions: requestOptions, data: answer as T);
  }
}

void main() {
  test('reads the latest answer to the privacy consent', () {
    expect(ClientDataReport(identity: const {}).consent, isNull);

    final report = ClientDataReport(
      identity: const {
        'consents': [
          {'statistics': true, 'answeredAt': '2026-12-26T10:00:00Z'},
          {'onlineStatus': true},
        ],
      },
    );

    expect(report.consent!.statistics, isTrue);
    expect(report.consent!.onlineStatus, isFalse);
    expect(report.consentDate!.toUtc(), DateTime.utc(2026, 12, 26, 10));
  });

  const identity = {
    'displayName': 'Jane Doe',
    'deviceIdentifier': 'Pixel',
    'registrationDate': '2026-01-02T03:04:05Z',
    'lastTokenRefreshDate': '2026-12-01T00:00:00Z',
    'groups': ['Choir'],
  };
  const media = {
    'favorites': [
      {
        'name': 'A',
        'entries': [{}, {}],
      },
      {
        'name': 'B',
        'entries': [{}],
      },
    ],
    'settings': {
      'categories': ['appearance'],
    },
    'shareLinks': [{}],
    'notifications': [],
  };

  test('summarizes the data of both services', () async {
    final report = await ClientDataService.withApi(
      _Server({'/identity/client/data': identity, '/media/clientData': media}),
    ).load();

    expect(report.incomplete, isFalse);
    expect(report.displayName, 'Jane Doe');
    expect(report.toJson()['identity']['groups'], ['Choir']);
    expect(report.groups, ['Choir']);
    expect(report.registrationDate!.toUtc(), DateTime.utc(2026, 1, 2, 3, 4, 5));
    expect(report.favoriteLists, 2);
    expect(report.favoriteEntries, 3);
    expect(report.settingsCategories, ['appearance']);
    expect(report.shareLinks, 1);
    expect(report.notifications, 0);
    expect(report.toJson()['media'], media);
  });

  test('keeps the loaded part, when a service fails', () async {
    final report = await ClientDataService.withApi(
      _Server({'/identity/client/data': identity}),
    ).load();

    expect(report.incomplete, isTrue);
    expect(report.media, isNull);
    expect(report.favoriteLists, 0);
  });

  test('fails, when no part could be loaded', () async {
    await expectLater(
      ClientDataService.withApi(_Server({}, 429)).load(),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          429,
        ),
      ),
    );
  });

  test('reports nothing without data', () {
    final report = ClientDataReport();

    expect(report.incomplete, isTrue);
    expect(report.settingsCategories, isEmpty);
    expect(report.groups, isEmpty);
    expect(report.lastActivity, isNull);
  });
}

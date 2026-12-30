import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/common/api.dart';

Announcement announcement(String id, DateTime updatedAt) => Announcement(
  notificationId: id,
  title: 'Title $id',
  message: 'Message',
  severity: 1,
  updatedAt: updatedAt,
);

Map<String, dynamic> json(String id, DateTime updatedAt) => {
  'notificationId': id,
  'title': 'Title $id',
  'message': 'Message',
  'severity': 1,
  'updatedAt': updatedAt.toIso8601String(),
};

class _Server extends Fake implements ApiService {
  /// Announcements answered by the server or null, if it is not reachable.
  List<Map<String, dynamic>>? active = [];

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
    if (active == null) {
      throw DioException(requestOptions: requestOptions);
    }

    return Response<T>(requestOptions: requestOptions, data: active as T);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = AnnouncementService.getInstance();
  final changed = DateTime.utc(2026, 11, 2);

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('returns an empty list instead of failing without a server', () async {
    expect(await service.getActive(), isEmpty);
  });

  test('parses the announcements sent by the server', () {
    final parsed = Announcement.fromJson({
      'notificationId': 'a',
      'title': 'Maintenance',
      'message': 'Tonight',
      'severity': 2,
      'validFrom': null,
      'validTo': '2026-11-03T20:00:00Z',
      'updatedAt': '2026-11-02T10:00:00Z',
      'clientIds': [],
      'groups': [],
    });

    expect(parsed.severity, 2);
    expect(parsed.validTo, DateTime.utc(2026, 11, 3, 20));
  });

  test('shows the banner by default', () async {
    expect(await service.showBanner(), isTrue);
    await service.setShowBanner(false);
    expect(await service.showBanner(), isFalse);
  });

  test('hides dismissed announcements until they are changed', () async {
    final a = announcement('a', changed);
    final b = announcement('b', changed);
    await service.dismiss(a);

    expect(await service.notDismissed([a, b]), [b]);

    final edited = announcement('a', changed.add(const Duration(hours: 1)));
    expect(await service.notDismissed([edited, b]), [edited, b]);
  });

  test('forgets dismissed announcements, which are not active', () async {
    final a = announcement('a', changed);
    await service.dismiss(a);
    await service.notDismissed([]);

    expect(await service.notDismissed([a]), [a]);
  });

  group('banner', () {
    late _Server server;
    late AnnouncementService banner;

    List<String> visibleIds() =>
        banner.visible.value.map((a) => a.notificationId).toList();

    setUp(() {
      server = _Server()..active = [json('a', changed), json('b', changed)];
      banner = AnnouncementService.withApi(server);
    });

    test('shows the active announcements after a refresh', () async {
      await banner.refresh();

      expect(visibleIds(), ['a', 'b']);
    });

    test('removes dismissed announcements and restores them', () async {
      await banner.refresh();
      final a = banner.visible.value.first;

      await banner.dismiss(a);
      expect(visibleIds(), ['b']);

      await banner.restore(a);
      expect(visibleIds(), ['a', 'b']);
    });

    test('shows nothing while the banner is disabled', () async {
      await banner.setShowBanner(false);
      await banner.refresh();
      expect(visibleIds(), isEmpty);

      await banner.setShowBanner(true);
      expect(visibleIds(), ['a', 'b']);
    });

    test('keeps announcements and dismissals without a server', () async {
      await banner.refresh();
      await banner.dismiss(banner.visible.value.first);

      server.active = null;
      await banner.refresh();
      expect(visibleIds(), ['b']);

      server.active = [json('a', changed), json('b', changed)];
      await banner.refresh();
      expect(visibleIds(), ['b']);
    });

    test('shows new announcements on the next refresh', () async {
      await banner.refresh();
      server.active = [json('c', changed)];

      await banner.refresh();
      expect(visibleIds(), ['c']);
    });
  });
}

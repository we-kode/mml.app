import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/player/play_report.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/player/playback_statistics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  late List<List<PlayReport>> sent;
  late Object? error;
  late PlaybackStatisticsService service;

  Record record([String id = 'r1']) =>
      Record(recordId: id, title: 'Title', checksum: 'c', duration: 600000);

  void advance(int seconds) => now = now.add(Duration(seconds: seconds));

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({'shareStatistics': 'true'});
    now = DateTime.utc(2026, 12, 3, 12);
    sent = [];
    error = null;
    service = PlaybackStatisticsService.test(
      (plays) async {
        if (error != null) throw error!;
        sent.add(plays);
      },
      () => now,
      SecureStorageService.getInstance(),
    );
  });

  test('reports the listened time without pauses', () async {
    service.start(record());
    service.setPlaying(true);
    advance(30);
    service.setPlaying(false);
    advance(100);
    service.setPlaying(true);
    advance(15);
    await service.finish(completed: true);

    final play = sent.single.single;
    expect(play.recordId, 'r1');
    expect(play.listenedSeconds, 45);
    expect(play.completed, isTrue);
    expect(play.toJson()['startedAt'], '2026-12-03T12:00:00.000Z');
  });

  test('reports nothing without the consent of the user', () async {
    FlutterSecureStorage.setMockInitialValues({});
    expect(await service.isEnabled(), isFalse);
    service.start(record());
    service.setPlaying(true);
    advance(60);
    await service.finish();
    expect(service.pending, isEmpty);

    await service.setEnabled(true);
    await service.flush();

    expect(sent, isEmpty);
  });

  test('ignores short plays and records of offline playlists', () async {
    service.start(record());
    service.setPlaying(true);
    advance(9);
    await service.finish(skipped: true);

    service.start(
      LocalRecord(recordId: 'l1', checksum: 'c', playlist: Playlist(id: 1)),
    );
    service.setPlaying(true);
    advance(60);
    await service.finish();

    expect(sent, isEmpty);
  });

  test('does not report livestreams', () async {
    service.start(Livestream(recordId: 'live'));
    service.setPlaying(true);
    advance(60);
    await service.finish();

    expect(sent, isEmpty);
  });

  test('starting another record finishes the running play', () async {
    service.start(record('r1'));
    service.setPlaying(true);
    advance(20);
    service.start(record('r2'));
    await Future<void>.delayed(Duration.zero);

    expect(sent.single.single.recordId, 'r1');
  });

  test('retries a failed send once and then drops the plays', () async {
    error = DioException(requestOptions: RequestOptions());
    service.start(record());
    service.setPlaying(true);
    advance(20);
    await service.finish();
    expect(service.pending, hasLength(1));

    await service.flush();
    expect(service.pending, isEmpty);
    expect(sent, isEmpty);
  });

  test('stops reporting if the server does not support statistics', () async {
    final options = RequestOptions();
    error = DioException(
      requestOptions: options,
      response: Response(requestOptions: options, statusCode: 404),
    );
    service.start(record());
    service.setPlaying(true);
    advance(20);
    await service.finish();
    error = null;

    service.start(record());
    service.setPlaying(true);
    advance(20);
    await service.finish();

    expect(sent, isEmpty);
    expect(service.pending, isEmpty);
  });
}

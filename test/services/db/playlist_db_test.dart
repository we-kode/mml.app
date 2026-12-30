import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.tekartik.sqflite');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final service = PlaylistDBService.getInstance();
  var rows = <Map<String, Object?>>[];
  late Directory directory;

  Map<String, Object?> record(String id) => {
    'playlistId': 1,
    'playlistName': 'playlist',
    'recordId': id,
    'title': id,
    'checksum': id,
    'duration': '1',
  };

  setUpAll(() {
    directory = Directory.systemTemp.createTempSync('mml_app_test');
    databaseFactory = databaseFactorySqflitePlugin;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final sql = call.arguments is Map
          ? '${(call.arguments as Map)['sql']}'
          : '';
      return switch (call.method) {
        'getDatabasesPath' => directory.path,
        'openDatabase' => {'id': 1},
        'query' when sql.contains('user_version') => [
          {'user_version': 6},
        ],
        'query' when sql.contains('COUNT') => [
          {'COUNT(*)': 150},
        ],
        'query' => rows,
        _ => null,
      };
    });
  });

  tearDownAll(() {
    messenger.setMockMethodCallHandler(channel, null);
    directory.deleteSync(recursive: true);
  });

  test('a page of a playlist knows the number of all its records', () async {
    rows = [record('a'), record('b')];

    final page = await service.load(null, 0, 2, 1, RecordViewSettings());

    expect(page.totalCount, 150);
    expect(page.nonNulls, hasLength(2));
  });

  test('a page of the playlists knows the number of all playlists', () async {
    rows = [
      {'id': 1, 'name': 'playlist'},
    ];

    final page = await service.getPlaylists(null, 100, 1);

    expect(page.totalCount, 150);
    expect(page[100]?.getDisplayDescription(), 'playlist');
  });

  test('shuffle reaches every record, also the only one', () async {
    rows = [record('a')];
    expect((await service.next('a', 1, shuffle: true))?.recordId, 'a');

    rows = [record('a'), record('b')];
    final reached = <String?>{
      for (var i = 0; i < 100; i++)
        (await service.next('a', 1, shuffle: true))?.recordId,
    };
    expect(reached, {'a', 'b'});
  });
}

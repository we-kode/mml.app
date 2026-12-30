import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/download_result.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/records/waveform.dart';
import 'package:mml_app/view_models/records/download.dart';

/// Files, which are already on the device for [existing] records, which the server refuses for [refused] records and whose
/// connection breaks for [broken] records.
class _Files extends Fake implements FileService {
  final Set<String> existing;
  final Set<String> refused;
  final Set<String> broken;
  final List<String> downloaded = [];
  final List<bool> silent = [];
  void Function()? onDownload;

  _Files({
    this.existing = const {},
    this.refused = const {},
    this.broken = const {},
  });

  @override
  Future<void> download(
    Record record, {
    ProgressCallback? onProgress,
    void Function()? onError,
    bool silent = false,
  }) async {
    this.silent.add(silent);
    onDownload?.call();
    if (existing.contains(record.recordId)) {
      return;
    }

    final options = RequestOptions(path: record.recordId!);
    if (refused.contains(record.recordId)) {
      throw DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 403),
      );
    }

    if (broken.contains(record.recordId)) {
      throw DioException(requestOptions: options);
    }

    downloaded.add(record.recordId!);
    onProgress?.call(10, 10);
  }
}

/// Waveform service, which records the saved peaks.
class _Waveform extends Fake implements WaveformService {
  final List<String> saved = [];

  @override
  Future<void> save(Record record) async => saved.add(record.recordId!);
}

/// Database, which records the added records.
class _Db extends Fake implements PlaylistDBService {
  final List<String> added = [];

  @override
  Future addRecord(Record record, List<dynamic> playlists) async =>
      added.add(record.recordId!);
}

void main() {
  Record record(String id) => Record(recordId: id, checksum: 'c$id');
  List<Record> records(String ids) => ids.split('').map(record).toList();
  List<String?> ids(List<Record> records) =>
      records.map((r) => r.recordId).toList();

  test('adds all downloaded records to the playlists silently', () async {
    final db = _Db();
    final files = _Files();
    final waveform = _Waveform();
    final vm = RecordsDownloadDialogViewModel(
      files: files,
      db: db,
      waveform: waveform,
    );

    final result = await vm.download(records('ab'), [1], '?');

    expect(result.completed, isTrue);
    expect(db.added, ['a', 'b']);
    expect(files.silent, [true, true]);
    // the waveform is saved for offline playback
    expect(waveform.saved, ['a', 'b']);
  });

  test('adds records, which are already on the device', () async {
    final db = _Db();
    final files = _Files(existing: {'a'});
    final vm = RecordsDownloadDialogViewModel(
      files: files,
      db: db,
      waveform: _Waveform(),
    );

    expect((await vm.download(records('ab'), [1], '?')).completed, isTrue);
    expect(files.downloaded, ['b']);
    expect(db.added, ['a', 'b']);
  });

  test(
    'skips records refused by the server and downloads the others',
    () async {
      final db = _Db();
      final files = _Files(refused: {'b'});
      final vm = RecordsDownloadDialogViewModel(
        files: files,
        db: db,
        waveform: _Waveform(),
      );

      final result = await vm.download(records('abc'), [1], '?');

      expect(ids(result.failed), ['b']);
      expect(result.interrupted, isFalse);
      expect(db.added, ['a', 'c']);
    },
  );

  test('stops, if the server can not be reached anymore', () async {
    final db = _Db();
    final files = _Files(refused: {'a'}, broken: {'b'});
    final vm = RecordsDownloadDialogViewModel(
      files: files,
      db: db,
      waveform: _Waveform(),
    );

    final result = await vm.download(records('abcd'), [1], '?');

    expect(ids(result.failed), ['a', 'b', 'c', 'd']);
    expect(result.interrupted, isTrue);
    expect(files.downloaded, isEmpty);
    expect(db.added, isEmpty);
  });

  test('stops after the current record, when cancelled', () async {
    final db = _Db();
    final files = _Files();
    final vm = RecordsDownloadDialogViewModel(
      files: files,
      db: db,
      waveform: _Waveform(),
    );
    files.onDownload = vm.cancel;

    final result = await vm.download(records('abc'), [1], '?');

    expect(db.added, ['a']);
    expect(ids(result.failed), ['b', 'c']);
  });

  testWidgets('tells the result once, unless it was cancelled', (tester) async {
    for (final cancelled in [false, true]) {
      final results = <DownloadResult>[];
      final files = _Files();
      final vm = RecordsDownloadDialogViewModel(
        files: files,
        db: _Db(),
        waveform: _Waveform(),
      );
      if (cancelled) {
        files.onDownload = vm.cancel;
      }
      Widget screen() => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          key: UniqueKey(),
          builder: (context) {
            vm.init(context, records('ab'), [1], onFinished: results.add);
            return const SizedBox();
          },
        ),
      );
      await tester.pumpWidget(screen());
      await tester.pumpWidget(screen());
      await tester.pump();

      expect(results, hasLength(cancelled ? 0 : 1));
      expect(files.downloaded, cancelled ? ['a'] : ['a', 'b']);
    }
  });
}

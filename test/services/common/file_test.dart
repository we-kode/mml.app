import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/file.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/util/xor_encryptor.dart';

/// Adapter, which answers with the chunks of the stream.
class _Adapter implements HttpClientAdapter {
  Stream<Uint8List> Function() body;

  _Adapter(this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody(body(), 200);

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final record = Record(recordId: 'id', checksum: 'checksum');
  final first = Uint8List.fromList([1, 2]);
  final second = Uint8List.fromList([3]);
  late Directory directory;
  late File file;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.serverName.key: 'example.com',
      StorageKey.crypto.key: '7',
    });
    directory = Directory.systemTemp.createTempSync('mml_app_test');
    Directory('${directory.path}/records').createSync();
    file = File('${directory.path}/records/checksum');
    messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    directory.deleteSync(recursive: true);
  });

  test('a download exists only after it is complete', () async {
    final existed = <bool>[];
    final service = FileService.withApi(
      ApiService.withAdapter(
        _Adapter(() => Stream.fromIterable([first, second])),
      ),
    );

    await service.download(
      record,
      silent: true,
      onProgress: (_, _) => existed.add(file.existsSync()),
    );

    expect(existed, [false, false]);
    expect(XorEncryptor.decrypt(file.readAsBytesSync(), 7), [
      ...first,
      ...second,
    ]);
  });

  test('a failed download leaves no file', () async {
    var failed = false;
    final service = FileService.withApi(
      ApiService.withAdapter(
        _Adapter(() async* {
          yield first;
          throw const SocketException('lost');
        }),
      ),
    );

    await service.download(record, silent: true, onError: () => failed = true);

    expect(failed, isTrue);
    expect(file.parent.listSync(), isEmpty);
  });

  test('a download replaces the rest of a cut off one', () async {
    File('${file.path}.part').writeAsBytesSync([9, 9, 9]);
    final service = FileService.withApi(
      ApiService.withAdapter(_Adapter(() => Stream.value(first))),
    );

    await service.download(record, silent: true);

    expect(XorEncryptor.decrypt(file.readAsBytesSync(), 7), first);
    expect(file.parent.listSync(), hasLength(1));
  });
}

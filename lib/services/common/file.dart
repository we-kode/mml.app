import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/util/xor_encryptor.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service which handles operations on files on disk.
class FileService {
  /// Instance of the service.
  static final FileService _instance = FileService._();

  /// Returns the singleton instance of the [FileService].
  static FileService getInstance() {
    return _instance;
  }

  /// Returns the actual folder to store the offline records.
  Future<String> get _folder async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/records';
  }

  // Service to show messages.
  final MessengerService _messengerService = MessengerService.getInstance();

  /// Private constructor of the service.
  FileService._([ApiService? api]) : _api = api ?? ApiService.getInstance();

  /// Creates a service, that downloads the files with the [api].
  @visibleForTesting
  factory FileService.withApi(ApiService api) => FileService._(api);

  final ApiService _api;

  /// Creates folder where to store downloaded records.
  Future<void> createFolder() async {
    await Directory(await _folder).create(recursive: true);
  }

  /// Removes all saved files from records folder.
  Future<void> clear() async {
    final files = Directory(await _folder).listSync();
    for (FileSystemEntity entity in files) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }

  /// Removes saved file with [fileName] and its peaks from disk.
  Future<void> remove(String fileName) async {
    for (final file in [
      File('${await _folder}/$fileName'),
      File('${await _folder}/$fileName$_peaksSuffix'),
      File('${await _folder}/$fileName$_partSuffix'),
    ]) {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  static const String _peaksSuffix = '.peaks';

  // a download cut off, e.g. by the end of the app, must not pass as complete
  static const String _partSuffix = '.part';

  /// Returns the loudness peaks saved with the downloaded [record], or null.
  Future<List<int>?> peaks(Record record) async {
    final file = File('${await _folder}/${record.checksum}$_peaksSuffix');
    return await file.exists() ? await file.readAsBytes() : null;
  }

  /// Saves the loudness [peaks] from 0 to 255 with the [record], if it is
  /// downloaded, so its waveform shows offline.
  Future<void> savePeaks(Record record, List<int> peaks) async {
    if (await exists(record)) {
      await File('${await _folder}/${record.checksum}$_peaksSuffix')
          .writeAsBytes(Uint8List.fromList(peaks));
    }
  }

  /// Downloads the [record] from server if not already available on disk.
  ///
  /// [onProgress] shows the progress of downloading. If [silent] is true, errors are not shown to the user.
  Future<void> download(
    Record record, {
    ProgressCallback? onProgress,
    VoidCallback? onError,
    bool silent = false,
  }) async {
    var savePath = '${await _folder}/${record.checksum}';
    final cryptFile = File(savePath);

    if ((await cryptFile.exists()) && (await cryptFile.length()) > 0) {
      return;
    }

    final cryptKey = await SecureStorageService.getInstance().get(
      StorageKey.crypto,
    );

    Response<ResponseBody> response = await _api.request<ResponseBody>(
      '/media/stream/${record.recordId}',
      options: Options(
        responseType: ResponseType.stream,
        receiveTimeout: Duration.zero,
        extra: {ApiService.silentErrorsKey: silent},
      ),
    );

    var size =
        int.tryParse(response.headers["content-length"]?.first ?? "") ?? 0;
    var downloadedAndEncryptedSize = 0;
    final partFile = File('$savePath$_partSuffix');

    try {
      if (await partFile.exists()) {
        await partFile.delete();
      }

      await (response.data?.stream as Stream<Uint8List>)
          .asyncMap((Uint8List chunk) async {
            final encryptChunk = XorEncryptor.encrypt(
              chunk,
              int.parse(cryptKey!),
            );

            await partFile.writeAsBytes(encryptChunk, mode: FileMode.append);

            if (onProgress != null) {
              downloadedAndEncryptedSize += chunk.length;
              onProgress(downloadedAndEncryptedSize, size);
            }

            return encryptChunk;
          })
          .listen((event) {})
          .asFuture();
      await partFile.rename(savePath);
    } catch (e) {
      if (!silent) {
        _messengerService.showMessage(_messengerService.downloadError);
      }
      if (await partFile.exists()) {
        await partFile.delete();
      }
      onError?.call();
    }
  }

  /// Whether the file of the downloaded [record] exists on the device.
  Future<bool> exists(Record record) async {
    return File('${await _folder}/${record.checksum}').exists();
  }

  /// Loads file with [record] as decrypted byte chunked stream.
  Future<File> getFile(Record record) async {
    final file = File('${await _folder}/${record.checksum}');
    if (!(await file.exists())) {
      await download(
        record,
        onError: () {
          _messengerService.showMessage(_messengerService.fileNotFound);
          throw Exception("File not found!");
        },
      );
    }

    return file;
  }
}

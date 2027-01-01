import 'package:flutter/services.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/playlists/import.dart';

/// View model of the import of files, with which the app was opened.
class ImportViewModel {
  static const MethodChannel _platform = MethodChannel('de.wekode.mml');

  /// Returns the content of the file the app was opened with or null. Files,
  /// which cannot be read, are reported to the user.
  Future<String?> openedFile() async {
    try {
      return await _platform.invokeMethod<String>('getOpenFileUrl');
    } on PlatformException catch (e) {
      final messenger = MessengerService.getInstance();
      messenger.showMessage(
        e.code == 'fileTooLarge'
            ? messenger.fileTooLarge(e.details as int? ?? 0)
            : messenger.notCompatibleFile,
      );
      return null;
    }
  }

  /// Imports the [content] of a file, see [ImportService.import].
  Future<List<String>> import(
    String content, {
    required DownloadIntoPlaylist download,
    required bool Function() isActive,
  }) => ImportService.getInstance().import(
    content: content,
    download: download,
    isActive: isActive,
  );
}

import 'package:flutter/foundation.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/view_models/common/disposable_notifier.dart';

/// Base of the view models of the sections of the settings, whose changes
/// are backed up on the server.
abstract class SettingsSectionViewModel extends ChangeNotifier
    with DisposableNotifier {
  /// Storage of the settings on this device.
  @protected
  final SecureStorageService storage = SecureStorageService.getInstance();

  /// Loads the values of the section.
  Future<void> load();

  /// Backs up a changed setting and shows it.
  @protected
  void changed() {
    SettingsSyncService.getInstance().changed();
    notifyListeners();
  }

  /// Saves the [value] of the setting with the [key], backs it up and shows
  /// it.
  @protected
  Future<void> saveFlag(StorageKey key, bool value) async {
    await storage.setFlag(key, value);
    changed();
  }
}

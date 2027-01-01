import 'package:flutter/foundation.dart';
import 'package:mml_app/models/share/share_options.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/services/share/share.dart';

/// View model of the page with the defaults of share links.
class ShareSettingsViewModel extends ChangeNotifier {
  final ShareService _service = ShareService.getInstance();

  /// The default options of new links. Fields change them.
  late ShareOptions options;

  /// Whether links are created with the defaults without asking.
  bool useDefaults = false;

  late final Future<bool> _loaded = _load();

  /// Loads the defaults once.
  Future<bool> load() => _loaded;

  Future<bool> _load() async {
    options = await _service.loadDefaults();
    useDefaults = await _service.useDefaults();
    return true;
  }

  /// Changes, whether links are created with the defaults without asking.
  Future<void> setUseDefaults(bool value) {
    useDefaults = value;
    notifyListeners();
    return save();
  }

  /// Saves the defaults and synchronizes them.
  Future<void> save() async {
    await _service.saveDefaults(options, useDefaults);
    SettingsSyncService.getInstance().changed();
  }
}

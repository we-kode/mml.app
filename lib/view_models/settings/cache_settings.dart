import 'package:flutter/foundation.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/view_models/settings/settings_section.dart';

/// View model of the settings of the cache of the covers.
class CacheSettingsViewModel extends SettingsSectionViewModel {
  /// Days, after which unused covers are removed.
  int get days => ImageCacheManager().durationLimit;

  /// Size of the cache in megabytes, notifies about changes.
  ValueListenable<double> get size => ImageCacheManager().cacheSizeMB;

  @override
  Future<void> load() async {}

  /// Sets the [days], after which unused covers are removed.
  Future<void> updateDays(int days) async {
    await ImageCacheManager().updateLimits(maxCacheTime: days);
    changed();
  }

  /// Clears the cache of the app.
  Future<void> clear() async {
    final messenger = MessengerService.getInstance();
    try {
      await ImageCacheManager().clearCache();
      messenger.showMessage(messenger.cacheCleared);
    } catch (e) {
      messenger.showMessage(messenger.cacheClearedFailed);
    }
  }
}

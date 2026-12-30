import 'package:mml_app/services/client/online_status.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/player/playback_statistics.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/view_models/settings/settings_section.dart';

/// View model of the settings, which decide about the data shared with the
/// server.
class PrivacySettingsViewModel extends SettingsSectionViewModel {
  final SettingsSyncService _backup = SettingsSyncService.getInstance();

  /// Whether admins see the online status of the client.
  late bool showOnlineStatus;

  /// Whether finished plays are reported to the anonymous statistics.
  late bool shareStatistics;

  /// Whether the favorites are stored on the server.
  late bool favoriteBackup;

  /// Whether the personal settings are stored on the server.
  late bool settingsBackup;

  /// Categories of the personal settings stored on the server.
  late Set<SettingsCategory> backupCategories;

  @override
  Future<void> load() async {
    showOnlineStatus = await OnlineStatusService.getInstance().isEnabled();
    shareStatistics = await PlaybackStatisticsService.getInstance().isEnabled();
    favoriteBackup = await FavoriteSyncService.getInstance().isEnabled();
    final backup = await _backup.loadState();
    settingsBackup = backup.enabled;
    backupCategories = backup.categories;
  }

  /// Sets whether admins see the online status of the client.
  Future<void> updateShowOnlineStatus(bool value) async {
    showOnlineStatus = value;
    await OnlineStatusService.getInstance().setEnabled(value);
    await PrivacyConsentService.getInstance().changed();
    changed();
  }

  /// Sets whether finished plays are reported to the anonymous statistics.
  Future<void> updateShareStatistics(bool value) async {
    shareStatistics = value;
    await PlaybackStatisticsService.getInstance().setEnabled(value);
    await _consentChanged();
  }

  /// Sets whether the favorites are stored on the server.
  Future<void> updateFavoriteBackup(bool value) async {
    favoriteBackup = value;
    await FavoriteSyncService.getInstance().setEnabled(value);
    await _consentChanged();
  }

  /// Sets whether the personal settings are stored on the server.
  Future<void> updateSettingsBackup(bool value) async {
    settingsBackup = value;
    await _backup.setEnabled(value);
    await _consentChanged();
  }

  // choices, which are part of the consent, but not of the backup
  Future<void> _consentChanged() async {
    await PrivacyConsentService.getInstance().changed();
    notifyListeners();
  }

  /// Sets whether the settings [category] is stored on the server.
  Future<void> updateBackupCategory(
    SettingsCategory category,
    bool value,
  ) async {
    value ? backupCategories.add(category) : backupCategories.remove(category);
    await _backup.setCategory(category, value);
    notifyListeners();
  }
}

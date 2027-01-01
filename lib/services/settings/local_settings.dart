import 'package:material_ui/material_ui.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/settings/app_language.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/models/share/share_options.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/services/client/online_status.dart';
import 'package:mml_app/services/player/playback_resume.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service that reads the personal settings of the device by category and applies settings received from the server.
class LocalSettingsService {
  /// Instance of the service.
  static final LocalSettingsService _instance = LocalSettingsService._();

  final SecureStorageService _store = SecureStorageService.getInstance();
  final AppearanceService _appearance = AppearanceService.getInstance();

  /// Private constructor of the service.
  LocalSettingsService._();

  /// Returns the singleton instance of the [LocalSettingsService].
  static LocalSettingsService getInstance() {
    return _instance;
  }

  /// Returns the values of the [categories] by category name.
  Future<Map<String, dynamic>> collect(
    Iterable<SettingsCategory> categories,
  ) async => {
    for (final category in categories) category.name: await _collect(category),
  };

  /// Applies the [values] of the [categories]. Missing or invalid values keep the settings of the device.
  Future<void> apply(
    Map<String, dynamic> values,
    Iterable<SettingsCategory> categories,
  ) async {
    for (final category in categories) {
      final value = values[category.name];
      if (value is Map<String, dynamic>) {
        await _apply(category, value);
      }
    }
  }

  Future<Map<String, dynamic>> _collect(SettingsCategory category) async {
    switch (category) {
      case SettingsCategory.appearance:
        return {
          'themeMode': _appearance.themeMode.name,
          'palette': _appearance.palette.name,
          'language': _appearance.language.name,
        };
      case SettingsCategory.list:
        return {
          ...(await RecordViewSettingsDBService.getInstance()
                  .loadRecordViewSettings())
              .toJson(),
          'folderView': await _flag(StorageKey.folderView),
          'playlistGrid': await _flag(StorageKey.playlistGrid),
          'grouping': RecordGrouping.parse(
            await _store.get(StorageKey.recordGrouping),
          ).name,
          'groupAlbumFirst': await _flag(StorageKey.groupAlbumFirst),
          'hiddenGroups': await GroupVisibilityService.getInstance()
              .hiddenGroups(),
        };
      case SettingsCategory.playback:
        return {
          'saveFilters': await _flag(StorageKey.saveFilters),
          'resumePlayback': await PlaybackResumeService.getInstance()
              .isEnabled(),
          'miniPlayerStart': await _flag(StorageKey.miniPlayerStart),
          'plainSeekBar': await _flag(StorageKey.plainSeekBar),
          'cacheDays':
              int.tryParse(await _store.get(StorageKey.cacheDuration) ?? '') ??
              ImageCacheManager.durationChoices.last,
        };
      case SettingsCategory.privacy:
        return {
          'showOnlineStatus': await OnlineStatusService.getInstance()
              .isEnabled(),
          'showAnnouncementBanner': await AnnouncementService.getInstance()
              .showBanner(),
        };
      case SettingsCategory.sharing:
        final share = ShareService.getInstance();
        final defaults = await share.loadDefaults();
        return {
          'validForHours': defaults.validForHours,
          'singleUse': defaults.singleUse,
          'allowListening': defaults.allowListening,
          'useDefaults': await share.useDefaults(),
        };
    }
  }

  Future<void> _apply(
    SettingsCategory category,
    Map<String, dynamic> value,
  ) async {
    switch (category) {
      case SettingsCategory.appearance:
        final mode = ThemeMode.values
            .where((mode) => mode.name == value['themeMode'])
            .firstOrNull;
        final palette = ColorPalette.values
            .where((palette) => palette.name == value['palette'])
            .firstOrNull;
        final language = AppLanguage.values
            .where((language) => language.name == value['language'])
            .firstOrNull;
        if (mode != null && mode != _appearance.themeMode) {
          await _appearance.setThemeMode(mode);
        }
        if (palette != null && palette != _appearance.palette) {
          await _appearance.setPalette(palette);
        }
        if (language != null && language != _appearance.language) {
          await _appearance.setLanguage(language);
        }
      case SettingsCategory.list:
        final db = RecordViewSettingsDBService.getInstance();
        final current = await db.loadRecordViewSettings();
        await db.saveRecordViewSettings(
          RecordViewSettings(
            genre: _bool(value['genre']) ?? current.genre,
            album: _bool(value['album']) ?? current.album,
            language: _bool(value['language']) ?? current.language,
            tracknumber: _bool(value['tracknumber']) ?? current.tracknumber,
            cover: _bool(value['cover']) ?? current.cover,
          ),
        );
        await _setFlag(StorageKey.folderView, value['folderView']);
        await _setFlag(StorageKey.playlistGrid, value['playlistGrid']);
        final grouping = value['grouping'];
        if (grouping is String &&
            RecordGrouping.values.any((g) => g.name == grouping)) {
          await _store.set(StorageKey.recordGrouping, grouping);
        }
        await _setFlag(StorageKey.groupAlbumFirst, value['groupAlbumFirst']);
        final hidden = value['hiddenGroups'];
        if (hidden is List) {
          await GroupVisibilityService.getInstance().setHiddenGroups(
            hidden.whereType<String>().toList(),
          );
        }
      case SettingsCategory.playback:
        if (_bool(value['saveFilters']) == false) {
          await RecordViewSettingsDBService.getInstance().clearID3Filter();
        }
        await _setFlag(StorageKey.saveFilters, value['saveFilters']);
        final resume = _bool(value['resumePlayback']);
        if (resume != null) {
          await PlaybackResumeService.getInstance().setEnabled(resume);
        }
        await _setFlag(StorageKey.miniPlayerStart, value['miniPlayerStart']);
        await _setFlag(StorageKey.plainSeekBar, value['plainSeekBar']);
        final days = value['cacheDays'];
        if (ImageCacheManager.durationChoices.contains(days) &&
            '$days' != await _store.get(StorageKey.cacheDuration)) {
          await ImageCacheManager().updateLimits(maxCacheTime: days as int);
        }
      case SettingsCategory.privacy:
        // the online status needs the consent given on this device, so it is
        // not taken over from another one
        final banner = _bool(value['showAnnouncementBanner']);
        if (banner != null) {
          await AnnouncementService.getInstance().setShowBanner(banner);
        }
      case SettingsCategory.sharing:
        final share = ShareService.getInstance();
        final current = await share.loadDefaults();
        final hours = value['validForHours'];
        await share.saveDefaults(
          ShareOptions(
            validForHours: ShareOptions.validForHoursChoices.contains(hours)
                ? hours as int
                : current.validForHours,
            singleUse: _bool(value['singleUse']) ?? current.singleUse,
            allowListening:
                _bool(value['allowListening']) ?? current.allowListening,
          ),
          _bool(value['useDefaults']) ?? await share.useDefaults(),
        );
    }
  }

  bool? _bool(Object? value) => value is bool ? value : null;

  Future<bool> _flag(StorageKey key) => _store.getFlag(key);

  Future<void> _setFlag(StorageKey key, Object? value) async {
    final flag = _bool(value);
    if (flag != null) {
      await _store.set(key, flag.toString());
    }
  }
}

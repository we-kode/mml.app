import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/models/client/client_group.dart';
import 'package:mml_app/services/client/group_visibility.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/services/playlists/favorite_sync.dart';
import 'package:mml_app/services/settings/settings_sync.dart';
import 'package:mml_app/services/client/online_status.dart';
import 'package:mml_app/services/player/playback_resume.dart';
import 'package:mml_app/services/player/playback_statistics.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/types/settings/settings_category.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/common/links.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/services/client/client_data.dart';
import 'package:mml_app/types/records/record_grouping.dart';
import 'package:mml_app/theme/wkd_size.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/settings/client_data.dart';
import 'package:mml_app/view_models/settings/faq.dart';
import 'package:mml_app/view_models/settings/licenses_overview.dart';
import 'package:mml_app/view_models/client/server_connection.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// View model of the settings screen.
class SettingsViewModel extends ChangeNotifier with InitOnce {
  /// Route of the settings screen.
  static String route = '/settings';

  /// Build context.
  late BuildContext _context;

  /// Router service used for navigation.
  final RouterService _routerService = RouterService.getInstance();

  /// DB service to update settings in db.
  final RecordViewSettingsDBService _dbService =
      RecordViewSettingsDBService.getInstance();

  /// Secure storage service.
  final SecureStorageService _secureStoreService =
      SecureStorageService.getInstance();

  /// [MessengerService] used to show messages in the app snackbar.
  final MessengerService _messengerService = MessengerService.getInstance();

  /// Service of the theme mode, color palette and language of the app.
  final AppearanceService appearance = AppearanceService.getInstance();

  /// Cache manager for the app images.
  ImageCacheManager get cacheManager => ImageCacheManager();

  /// version of the running app.
  late String version;

  /// settings for the records view.
  late RecordViewSettings recordViewSettings;

  // settings for saving filters.
  late bool saveFilters;

  /// Whether the announcements are shown in the banner.
  late bool showAnnouncementBanner;

  /// Whether the playback is continued after the app was restarted.
  late bool resumePlayback;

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

  /// Service, which backs up the personal settings on the server.
  final SettingsSyncService _settingsSync = SettingsSyncService.getInstance();

  /// Whether the user chooses the options of share links.
  late bool shareOptionsAvailable;

  /// Whether the user may share records and so manages download links.
  late bool shareLinksAvailable;

  /// Grouping of the records list.
  RecordGrouping grouping = RecordGrouping.dateAndAlbum;

  /// Whether the headers of the date and album groups show the album first.
  bool groupAlbumFirst = false;

  /// Whether a tapped record starts in the mini player instead of the full
  /// player.
  bool miniPlayerStart = false;

  /// Whether the player shows the plain seek bar instead of the waveform.
  bool plainSeekBar = false;

  /// Name of the user given at the registration, null while unknown.
  String? clientName;

  /// Server the app is registered at.
  String? serverName;

  /// Groups of the client. The user can hide groups, if there are at least
  /// two.
  List<ClientGroup> groups = [];

  /// Ids of the groups, whose records and livestreams are hidden.
  List<String> hiddenGroups = [];

  final GroupVisibilityService _groupVisibility =
      GroupVisibilityService.getInstance();

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) {
    return Future.microtask(() async {
      if (!context.mounted) {
        return false;
      }
      _context = context;
      var pkgInfo = await PackageInfo.fromPlatform();
      version = "${pkgInfo.version}.${pkgInfo.buildNumber}";
      recordViewSettings = await _dbService.loadRecordViewSettings();
      saveFilters = await _secureStoreService.getFlag(StorageKey.saveFilters);
      showAnnouncementBanner = await AnnouncementService.getInstance()
          .showBanner();
      resumePlayback = await PlaybackResumeService.getInstance().isEnabled();
      showOnlineStatus = await OnlineStatusService.getInstance().isEnabled();
      shareStatistics = await PlaybackStatisticsService.getInstance()
          .isEnabled();
      favoriteBackup = await FavoriteSyncService.getInstance().isEnabled();
      final settingsSyncState = await _settingsSync.loadState();
      settingsBackup = settingsSyncState.enabled;
      backupCategories = settingsSyncState.categories;
      await _loadShareState();
      unawaited(_refreshShareState());
      hiddenGroups = await _groupVisibility.hiddenGroups();
      unawaited(_refreshGroups());
      grouping = RecordGrouping.parse(
        await _secureStoreService.get(StorageKey.recordGrouping),
      );
      groupAlbumFirst = await _secureStoreService.getFlag(
        StorageKey.groupAlbumFirst,
      );
      miniPlayerStart = await _secureStoreService.getFlag(
        StorageKey.miniPlayerStart,
      );
      plainSeekBar = await _secureStoreService.getFlag(StorageKey.plainSeekBar);
      serverName = await _secureStoreService.get(StorageKey.serverName);
      clientName = await _secureStoreService.get(StorageKey.clientName);
      if (clientName == null) {
        unawaited(_loadClientName());
      }
      return true;
    });
  }

  // registrations before the name was stored ask the server for it
  Future<void> _loadClientName() async {
    try {
      final name = (await ClientDataService.getInstance().load()).displayName;
      if (name == null || name.isEmpty) {
        return;
      }

      await _secureStoreService.set(StorageKey.clientName, name);
      clientName = name;
      if (_context.mounted) {
        notifyListeners();
      }
    } catch (_) {
      // The profile shows the server only.
    }
  }

  /// Sets the [value] of the grouping of the records list.
  Future<void> updateGrouping(RecordGrouping value) async {
    grouping = value;
    await _secureStoreService.set(StorageKey.recordGrouping, value.name);
    _changed();
  }

  /// Sets whether the headers of the date and album groups show the album
  /// first.
  Future<void> updateGroupAlbumFirst(bool value) async {
    groupAlbumFirst = value;
    await _secureStoreService.setFlag(StorageKey.groupAlbumFirst, value);
    _changed();
  }

  /// Sets whether a tapped record starts in the mini player.
  Future<void> updateMiniPlayerStart(bool value) async {
    miniPlayerStart = value;
    await _secureStoreService.setFlag(StorageKey.miniPlayerStart, value);
    _changed();
  }

  /// Sets whether the player shows the plain seek bar.
  Future<void> updatePlainSeekBar(bool value) async {
    plainSeekBar = value;
    await _secureStoreService.setFlag(StorageKey.plainSeekBar, value);
    _changed();
  }

  void _changed() {
    _settingsSync.changed();
    notifyListeners();
  }

  Future<void> _loadShareState() async {
    final shareService = ShareService.getInstance();
    shareLinksAvailable =
        await shareService.canShare() || await shareService.hasLinks();
    shareOptionsAvailable = await shareService.userChoosesOptions();
  }

  Future<void> _refreshShareState() async {
    try {
      await ShareService.getInstance().refresh();
    } catch (_) {
      return;
    }

    final links = shareLinksAvailable;
    final options = shareOptionsAvailable;
    await _loadShareState();
    if (_context.mounted &&
        (links != shareLinksAvailable || options != shareOptionsAvailable)) {
      notifyListeners();
    }
  }

  Future<void> _refreshGroups() async {
    try {
      groups = await _groupVisibility.groups();
      hiddenGroups = await _groupVisibility.hiddenGroups();
    } catch (_) {
      return;
    }

    if (_context.mounted) {
      notifyListeners();
    }
  }

  /// Hides the records and livestreams of the groups with the [hidden] ids.
  Future<void> setHiddenGroups(List<String> hidden) async {
    hiddenGroups = hidden;
    await _groupVisibility.setHiddenGroups(hidden);
    _changed();
  }

  /// Color palettes the user can choose on this device.
  List<ColorPalette> get palettes => ColorPalette.values
      .where(
        (palette) =>
            palette != ColorPalette.system || appearance.systemColorsAvailable,
      )
      .toList();

  /// Chosen color palette or WeKoDe, if the chosen one is not available on
  /// this device.
  ColorPalette get palette => palettes.contains(appearance.palette)
      ? appearance.palette
      : ColorPalette.wekode;

  /// Width of the dropdowns of the settings.
  static const double dropdownWidth = WkdSize.dropdown;

  /// Start of the rows nested below a switch, aligned with its title: the
  /// padding of the tile, its icon and the gap to the title.
  static const double nestedIndent = WkdSpace.s4 + WkdSpace.s6 + WkdSpace.s3;

  /// Height of the dropdowns and buttons of the settings, lower than the
  /// text fields, so the rows stay calm.
  static const double controlHeight = WkdSpace.s12;

  /// Decoration of the dropdowns of the settings: the one of the theme,
  /// but [controlHeight] high.
  static InputDecorationThemeData dropdownDecoration(ThemeData theme) =>
      theme.dropdownMenuTheme.inputDecorationTheme!.copyWith(
        contentPadding: const EdgeInsets.fromLTRB(
          WkdSpace.s3,
          WkdSpace.s3,
          0,
          WkdSpace.s3,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: controlHeight,
          minHeight: controlHeight,
        ),
        suffixIconConstraints: const BoxConstraints.tightFor(
          width: controlHeight,
          height: controlHeight,
        ),
      );

  /// Height of the rows with a dropdown or the mode buttons, so they keep a
  /// gap between each other.
  static const double controlRowHeight = controlHeight + WkdSpace.s4;

  /// Icon and font size of the mode buttons, from which their height is
  /// computed.
  static const double _modeButtonFontSize = WkdSpace.s4 * 1.25;

  /// Style of the mode buttons, which are [controlHeight] high on all
  /// platforms.
  static const ButtonStyle modeButtonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: _modeButtonFontSize)),
    iconSize: WidgetStatePropertyAll(_modeButtonFontSize),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: 12,
        vertical: (controlHeight - _modeButtonFontSize) / 2,
      ),
    ),
  );

  /// Removes the registration of the client.
  Future<void> removeRegistration() =>
      ClientService.getInstance().removeRegistration();

  /// Redirects to the connection update screen.
  void changeServerConnection() {
    _routerService.pushNestedRoute(
      ServerConnectionViewModel.route,
      arguments: SubrouteArguments(
        titleOf: (locales) => locales.settingsSectionConnection,
      ),
    );
  }

  /// Redirects to the license overview screen.
  void showLicensesOverview() {
    _routerService.pushNestedRoute(
      LicensesOverviewViewModel.route,
      arguments: SubrouteArguments(titleOf: (locales) => locales.licenses),
    );
  }

  /// Opens the legal information in an in-app browser view.
  Future<void> showLegalInformation() =>
      LinkService.getInstance().openPage(AppConfig.legalInfoUrl);

  /// Opens the privacy policy in an in-app browser view.
  Future<void> showPrivacyPolicy() =>
      LinkService.getInstance().openPage(AppConfig.privacyUrl);

  /// Redirects to the screen with the data the server stores about the client.
  void showClientData() {
    _routerService.pushNestedRoute(
      ClientDataViewModel.route,
      arguments: SubrouteArguments(titleOf: (locales) => locales.clientData),
    );
  }

  /// Route of the page with the active download links of the user.
  static const String shareLinksRoute = '/shareLinks';

  /// Route of the page with the options of the share links of the user.
  static const String shareSettingsRoute = '/shareSettings';

  /// Redirects to the page with the options of the share links of the user.
  void showShareSettings() {
    _routerService.pushNestedRoute(
      shareSettingsRoute,
      arguments: SubrouteArguments(titleOf: (locales) => locales.shareSettings),
    );
  }

  /// Redirects to the page with the active download links of the user.
  void showShareLinks() {
    _routerService.pushNestedRoute(
      shareLinksRoute,
      arguments: SubrouteArguments(titleOf: (locales) => locales.shareMyLinks),
    );
  }

  /// Redirects to the faq screen.
  void showFAQ() {
    _routerService.pushNestedRoute(
      FAQViewModel.route,
      arguments: SubrouteArguments(titleOf: (locales) => locales.faq),
    );
  }

  /// Opens mail program to send feedback.
  Future<void> sendFeedback() async {
    if (AppConfig.supportEMail.isEmpty) {
      return;
    }
    final Uri uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEMail,
      query: _encodeQueryParameters(<String, String>{
        'subject': locales.appTitle,
      }),
    );
    await LinkService.getInstance().open(uri);
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }

  Future updateRecordViewSettings() async {
    await _dbService.saveRecordViewSettings(recordViewSettings);
    _changed();
  }

  /// Sets whether the personal settings are stored on the server.
  Future<void> updateSettingsBackup(bool value) async {
    settingsBackup = value;
    await _settingsSync.setEnabled(value);
    await PrivacyConsentService.getInstance().changed();
    notifyListeners();
  }

  /// Sets whether the settings [category] is stored on the server.
  Future<void> updateBackupCategory(
    SettingsCategory category,
    bool value,
  ) async {
    value ? backupCategories.add(category) : backupCategories.remove(category);
    await _settingsSync.setCategory(category, value);
    notifyListeners();
  }

  /// Sets whether the favorites are stored on the server.
  Future<void> updateFavoriteBackup(bool value) async {
    favoriteBackup = value;
    await FavoriteSyncService.getInstance().setEnabled(value);
    await PrivacyConsentService.getInstance().changed();
    notifyListeners();
  }

  /// Sets whether the playback is continued after the app was restarted.
  Future<void> updateResumePlayback(bool value) async {
    resumePlayback = value;
    await PlaybackResumeService.getInstance().setEnabled(value);
    _changed();
  }

  /// Sets whether admins see the online status of the client.
  Future<void> updateShowOnlineStatus(bool value) async {
    showOnlineStatus = value;
    await OnlineStatusService.getInstance().setEnabled(value);
    await PrivacyConsentService.getInstance().changed();
    _changed();
  }

  /// Sets whether finished plays are reported to the anonymous statistics.
  Future<void> updateShareStatistics(bool value) async {
    shareStatistics = value;
    await PlaybackStatisticsService.getInstance().setEnabled(value);
    await PrivacyConsentService.getInstance().changed();
    notifyListeners();
  }

  /// Sets whether the announcements are shown in the banner.
  Future<void> updateShowAnnouncementBanner(bool value) async {
    showAnnouncementBanner = value;
    await AnnouncementService.getInstance().setShowBanner(value);
    _changed();
  }

  /// Loads all active announcements including the dismissed ones.
  Future<List<Announcement>> announcements() =>
      AnnouncementService.getInstance().getActive();

  /// Updates the Save Filter settings.
  Future updateFilterSaveSettings() async {
    if (!saveFilters) {
      await _dbService.clearID3Filter();
    }
    await _secureStoreService.setFlag(StorageKey.saveFilters, saveFilters);
    _changed();
  }

  /// Sets the cache limit to [value] and notifies listeners.
  Future<void> updateCacheLimits({int? duration = 0}) async {
    await cacheManager.updateLimits(maxCacheTime: duration);
    _changed();
  }

  /// Clears the cache of the app.
  Future<void> clearCache() async {
    try {
      await cacheManager.clearCache();
      _messengerService.showMessage(_messengerService.cacheCleared);
    } catch (e) {
      _messengerService.showMessage(_messengerService.cacheClearedFailed);
    }
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/models/settings/color_palette.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/client/client.dart';
import 'package:mml_app/services/client/client_data.dart';
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/view_models/settings/cache_settings.dart';
import 'package:mml_app/view_models/settings/playback_settings.dart';
import 'package:mml_app/view_models/settings/privacy_settings.dart';
import 'package:mml_app/view_models/settings/record_settings.dart';
import 'package:mml_app/view_models/settings/settings_navigation.dart';
import 'package:mml_app/view_models/settings/settings_section.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// View model of the settings screen. The larger sections have view models of
/// their own.
class SettingsViewModel extends SettingsSectionViewModel with InitOnce {
  /// Route of the settings screen.
  static String route = '/settings';

  /// Route of the page with the active download links of the user.
  static const String shareLinksRoute = '/shareLinks';

  /// Route of the page with the options of the share links of the user.
  static const String shareSettingsRoute = '/shareSettings';

  /// Settings of the records list.
  final RecordSettingsViewModel records = RecordSettingsViewModel();

  /// Settings of the player.
  final PlaybackSettingsViewModel playback = PlaybackSettingsViewModel();

  /// Settings about the data shared with the server.
  final PrivacySettingsViewModel privacy = PrivacySettingsViewModel();

  /// Settings of the cache.
  final CacheSettingsViewModel cache = CacheSettingsViewModel();

  /// Pages the settings lead to.
  final SettingsNavigation navigation = SettingsNavigation();

  /// Service of the theme mode, color palette and language of the app.
  final AppearanceService appearance = AppearanceService.getInstance();

  /// Notifies about changes of all settings.
  late final Listenable changes = Listenable.merge([
    this,
    appearance,
    ..._sections,
  ]);

  List<SettingsSectionViewModel> get _sections => [
    records,
    playback,
    privacy,
    cache,
  ];

  /// version of the running app.
  late String version;

  /// Whether the announcements are shown in the banner.
  late bool showAnnouncementBanner;

  /// Whether the user chooses the options of share links.
  late bool shareOptionsAvailable;

  /// Whether the user may share records and so manages download links.
  late bool shareLinksAvailable;

  /// Name of the user given at the registration, null while unknown.
  String? clientName;

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) => initOnce(
    context,
    () => Future.microtask(() async {
      await load();
      return true;
    }),
  );

  @override
  Future<void> load() async {
    final package = await PackageInfo.fromPlatform();
    version = '${package.version}.${package.buildNumber}';
    showAnnouncementBanner = await AnnouncementService.getInstance()
        .showBanner();
    for (final section in _sections) {
      await section.load();
    }
    await _loadShareState();
    unawaited(_refreshShareState());
    clientName = await storage.get(StorageKey.clientName);
    if (clientName == null) {
      unawaited(_loadClientName());
    }
  }

  @override
  void dispose() {
    for (final section in _sections) {
      section.dispose();
    }
    super.dispose();
  }

  // registrations before the name was stored ask the server for it
  Future<void> _loadClientName() async {
    try {
      final name = (await ClientDataService.getInstance().load()).displayName;
      if (name == null || name.isEmpty) {
        return;
      }

      await storage.set(StorageKey.clientName, name);
      clientName = name;
      notifyListeners();
    } catch (_) {
      // The profile shows no name.
    }
  }

  Future<void> _loadShareState() async {
    final share = ShareService.getInstance();
    shareLinksAvailable = await share.canShare() || await share.hasLinks();
    shareOptionsAvailable = await share.userChoosesOptions();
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
    if (links != shareLinksAvailable || options != shareOptionsAvailable) {
      notifyListeners();
    }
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

  /// Removes the registration of the client.
  Future<void> removeRegistration() =>
      ClientService.getInstance().removeRegistration();

  /// Sets whether the announcements are shown in the banner.
  Future<void> updateShowAnnouncementBanner(bool value) async {
    showAnnouncementBanner = value;
    await AnnouncementService.getInstance().setShowBanner(value);
    changed();
  }

  /// Loads all active announcements including the dismissed ones.
  Future<List<Announcement>> announcements() =>
      AnnouncementService.getInstance().getActive();
}

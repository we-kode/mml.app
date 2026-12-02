import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/components/announcements_dialog.dart';
import 'package:mml_app/components/share_links_dialog.dart';
import 'package:mml_app/components/share_settings_dialog.dart';
import 'package:mml_app/services/favorite_sync.dart';
import 'package:mml_app/services/playback_resume.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/record_view_settings.dart';
import 'package:mml_app/services/announcements.dart';
import 'package:mml_app/services/client.dart';
import 'package:mml_app/services/db/record_view_settings_db.dart';
import 'package:mml_app/services/messenger.dart';
import 'package:mml_app/services/router.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/view_models/faq.dart';
import 'package:mml_app/view_models/licenses_overview.dart';
import 'package:mml_app/view_models/server_connection.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mml_app/components/delete_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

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

  /// Cache manager for the app images.
  final ImageCacheManager cacheManager = ImageCacheManager();

  /// Link of the privacy policy.
  final String privacyLink = "";

  /// Link of the legal information.
  final String legalInfoLink = "";

  /// E-Mail address for support requests.
  final String supportEMail = "";

  /// version of the running app.
  late String version;

  /// settings for the records view.
  late RecordViewSettings recordViewSettings;

  // settings for saving filters.
  late bool saveFilters;

  /// Whether the announcements are shown when the app starts.
  late bool showAnnouncementsOnStart;

  /// Whether the playback is continued after the app was restarted.
  late bool resumePlayback;

  /// Whether the favorites are stored on the server.
  late bool favoriteBackup;

  /// Whether the user chooses the options of share links.
  late bool shareOptionsAvailable;

  /// Whether the user may share records and so manages download links.
  late bool shareLinksAvailable;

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
      saveFilters =
          (await _secureStoreService.get(
                SecureStorageService.saveFiltersStorageKey,
              ) ??
              false) ==
          'true';
      showAnnouncementsOnStart = await AnnouncementService.getInstance()
          .showOnStart();
      resumePlayback = await PlaybackResumeService.getInstance().isEnabled();
      favoriteBackup = await FavoriteSyncService.getInstance().isEnabled();
      final shareService = ShareService.getInstance();
      try {
        await shareService.refresh().timeout(const Duration(seconds: 3));
      } catch (_) {
        // The last known values are used without connection.
      }
      shareLinksAvailable =
          await shareService.canShare() || await shareService.hasLinks();
      shareOptionsAvailable = await shareService.userChoosesOptions();
      return true;
    });
  }

  /// Calls the service method to remove the client registration.
  Future removeRegistration() async {
    var shouldDelete = await showDeleteDialog(_context);

    if (shouldDelete) {
      await ClientService.getInstance().removeRegistration();
    }
  }

  /// Redirects to the connection update screen.
  void changeServerConnection() {
    _routerService.pushNestedRoute(
      ServerConnectionViewModel.route,
      arguments: SubrouteArguments(),
    );
  }

  /// Redirects to the license overview screen.
  void showLicensesOverview() {
    _routerService.pushNestedRoute(
      LicensesOverviewViewModel.route,
      arguments: SubrouteArguments(),
    );
  }

  /// Opens the legal information in an in-app browser view.
  Future<void> showLegalInformation() =>
      _launch(Uri.parse(legalInfoLink), LaunchMode.inAppBrowserView);

  /// Opens the privacy policy in an in-app browser view.
  Future<void> showPrivacyPolicy() =>
      _launch(Uri.parse(privacyLink), LaunchMode.inAppBrowserView);

  Future<void> _launch(
    Uri uri, [
    LaunchMode mode = LaunchMode.platformDefault,
  ]) async {
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: mode);
    } catch (_) {
      launched = false;
    }
    if (!launched) {
      _messengerService.showMessage(_messengerService.linkNotOpened);
    }
  }

  /// Redirects to the faq screen.
  void showFAQ() {
    _routerService.pushNestedRoute(
      FAQViewModel.route,
      arguments: SubrouteArguments(),
    );
  }

  /// Opens mail program to send feedback.
  Future<void> sendFeedback() async {
    if (supportEMail.isEmpty) {
      return;
    }
    final Uri uri = Uri(
      scheme: 'mailto',
      path: supportEMail,
      query: _encodeQueryParameters(<String, String>{
        'subject': locales.appTitle,
      }),
    );
    await _launch(uri);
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
    notifyListeners();
  }

  /// Sets whether the favorites are stored on the server.
  Future<void> updateFavoriteBackup(bool value) async {
    favoriteBackup = value;
    await FavoriteSyncService.getInstance().setEnabled(value);
    notifyListeners();
  }

  /// Sets whether the playback is continued after the app was restarted.
  Future<void> updateResumePlayback(bool value) async {
    resumePlayback = value;
    await PlaybackResumeService.getInstance().setEnabled(value);
    notifyListeners();
  }

  /// Shows the dialog to edit the options of share links.
  Future<void> showShareSettings() async {
    await showDialog(
      context: _context,
      builder: (context) => const ShareSettingsDialog(),
    );
  }

  /// Shows the dialog that lists and deletes the active download links.
  Future<void> showShareLinks() async {
    await showDialog(
      context: _context,
      builder: (context) => const ShareLinksDialog(),
    );
  }

  /// Shows the info about the options of share links.
  Future<void> showShareSettingsInfo() async {
    await showDialog(
      context: _context,
      builder: (context) => AlertDialog(
        content: Text(locales.shareSettingsInfo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(locales.close),
          ),
        ],
      ),
    );
  }

  /// Sets whether the announcements are shown when the app starts.
  Future<void> updateShowAnnouncementsOnStart(bool value) async {
    showAnnouncementsOnStart = value;
    await AnnouncementService.getInstance().setShowOnStart(value);
    notifyListeners();
  }

  /// Shows all active announcements including the dismissed ones.
  Future<void> showAnnouncements() async {
    var announcements = await AnnouncementService.getInstance().getActive();
    if (!_context.mounted) {
      return;
    }

    await showDialog(
      context: _context,
      barrierDismissible: false,
      builder: (context) => AnnouncementsDialog(announcements: announcements),
    );
  }

  /// Updates the Save Filter settings.
  Future updateFilterSaveSettings() async {
    if (!saveFilters) {
      await _dbService.clearID3Filter();
    }
    await _secureStoreService.set(
      SecureStorageService.saveFiltersStorageKey,
      saveFilters.toString(),
    );
    notifyListeners();
  }

  /// Sets the cache limit to [value] and notifies listeners.
  Future<void> updateCacheLimits({int? duration = 0}) async {
    cacheManager.updateLimits(maxCacheTime: duration);
    notifyListeners();
  }

  /// Clears the cache of the app.
  Future<void> clearCache() async {
    var shouldDelete = await showDeleteDialog(_context);

    if (!shouldDelete) {
      return;
    }

    try {
      await cacheManager.clearCache();
      _messengerService.showMessage(_messengerService.cacheCleared);
    } catch (e) {
      _messengerService.showMessage(_messengerService.cacheClearedFailed);
    }
  }
}

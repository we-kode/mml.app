import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/announcement.dart';
import 'package:mml_app/services/api.dart';
import 'package:mml_app/services/secure_storage.dart';

/// Loads the announcements of the admins and stores which ones the user
/// dismissed.
class AnnouncementService {
  /// Instance of the announcement service.
  static final AnnouncementService _instance = AnnouncementService._();

  /// Instance of the [ApiService] to access the server with.
  final ApiService _apiService;

  /// Instance of the [SecureStorageService] to store the settings with.
  final SecureStorageService _store = SecureStorageService.getInstance();

  /// Announcements shown in the banner: active, not dismissed and only while
  /// the banner is enabled.
  final ValueNotifier<List<Announcement>> visible = ValueNotifier([]);

  List<Announcement> _active = [];

  /// Private constructor of the service.
  AnnouncementService._([ApiService? api])
    : _apiService = api ?? ApiService.getInstance();

  /// Creates a service, that loads the announcements with [api].
  @visibleForTesting
  factory AnnouncementService.withApi(ApiService api) {
    return AnnouncementService._(api);
  }

  /// Returns the singleton instance of the [AnnouncementService].
  static AnnouncementService getInstance() {
    return _instance;
  }

  /// Loads the announcements currently valid for this client. Returns an empty
  /// list on errors, e.g. for servers without announcements.
  Future<List<Announcement>> getActive() async {
    return await _load() ?? [];
  }

  /// Reloads the active announcements and updates [visible]. Keeps the last
  /// known announcements, if the server can not be reached.
  Future<void> refresh() async {
    var active = await _load();
    if (active != null) {
      _active = active;
      await notDismissed(_active);
    }

    await _updateVisible();
  }

  /// Whether the announcements are shown in the banner.
  Future<bool> showBanner() async {
    return await _store.get(SecureStorageService.showAnnouncementsStorageKey) !=
        'false';
  }

  /// Sets whether the announcements are shown in the banner.
  Future<void> setShowBanner(bool value) async {
    await _store.set(
      SecureStorageService.showAnnouncementsStorageKey,
      value.toString(),
    );
    await _updateVisible();
  }

  /// Returns the announcements of [announcements] the user did not dismiss and
  /// forgets dismissed announcements, which are not active anymore.
  Future<List<Announcement>> notDismissed(
    List<Announcement> announcements,
  ) async {
    var versions = announcements.map((a) => a.version).toSet();
    var dismissed = (await _dismissed()).where(versions.contains).toList();
    await _saveDismissed(dismissed);
    return announcements.where((a) => !dismissed.contains(a.version)).toList();
  }

  /// Dismisses the [announcement], so it is not shown in the banner until the
  /// admin changes it.
  Future<void> dismiss(Announcement announcement) async {
    var dismissed = await _dismissed();
    if (!dismissed.contains(announcement.version)) {
      await _saveDismissed([...dismissed, announcement.version]);
    }
    await _updateVisible();
  }

  /// Shows the dismissed [announcement] in the banner again.
  Future<void> restore(Announcement announcement) async {
    var dismissed = await _dismissed();
    await _saveDismissed(
      dismissed.where((version) => version != announcement.version).toList(),
    );
    await _updateVisible();
  }

  Future<List<Announcement>?> _load() async {
    try {
      var response = await _apiService.request(
        '/media/notification/active',
        options: Options(
          method: 'GET',
          extra: {ApiService.silentErrorsKey: true},
        ),
      );
      return List<Announcement>.from(
        (response.data as List).map((item) => Announcement.fromJson(item)),
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _updateVisible() async {
    var dismissed = await _dismissed();
    visible.value = await showBanner()
        ? _active.where((a) => !dismissed.contains(a.version)).toList()
        : [];
  }

  Future<List<String>> _dismissed() async {
    var value = await _store.get(
      SecureStorageService.dismissedAnnouncementsStorageKey,
    );
    if (value == null) {
      return [];
    }

    try {
      return List<String>.from(jsonDecode(value));
    } on FormatException {
      return [];
    }
  }

  Future<void> _saveDismissed(List<String> dismissed) async {
    await _store.set(
      SecureStorageService.dismissedAnnouncementsStorageKey,
      jsonEncode(dismissed),
    );
  }
}

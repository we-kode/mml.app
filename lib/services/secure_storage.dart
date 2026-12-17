import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mml_app/util/xor_encryptor.dart';

/// Service that handles data of the secure storage for the app.
class SecureStorageService {
  /// Instance of the secure storage service.
  static final SecureStorageService _instance = SecureStorageService._();

  /// Instance of the secure storage plugin to access the data from the
  /// secure storage.
  final _storage = const FlutterSecureStorage();

  /// Option to for encrypted shared preferences, required by android 14.
  final androidOptions = const AndroidOptions();

  /// Option to allow secure storage access the keychain of ios when phone is locked and app runs in background.
  final iOSOptions = const IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  // Matches keychain items regardless of their accessibility, e.g. items
  // stored by app versions before 1.2.0 with the default accessibility.
  final _anyAccessibilityOptions = const IOSOptions(accessibility: null);

  /// Key under which the app key is persisted.
  static const String appKeyStorageKey = 'appKey';

  /// Key under which the client id is persisted.
  static const String clientIdStorageKey = 'clientId';

  /// Key under which the client secret is persisted.
  static const String clientSecretStorageKey = 'clientSecret';

  /// Key under which the private rsa key is stored.
  static const String rsaPrivateStorageKey = 'rsaPrivate';

  /// Key under which the public rsa key is stored.
  static const String rsaPublicStorageKey = 'rsaPublic';

  /// Key under which the key for encryption is stored.
  static const String cryptoKey = 'crypto';

  /// Key under which the servername is persisted.
  static const String serverNameStorageKey = 'serverName';

  /// Key under which the skip intro flag is stored.
  static const String skipIntroStorageKey = 'skipIntro';

  /// Key under which the access token is persisted.
  static const String accessTokenStorageKey = 'a';

  /// Key under which the hierarchical folder view flag is stored.
  static const String folderViewStorageKey = 'isFolderView';

  /// Key under which the store filters flag is stored
  static const String saveFiltersStorageKey = 'saveFilters';

  /// Key under which the cache remove time is stored.
  static const String cacheDurationStorageKey = 'cacheDuration';

  /// Key under which the flag to show the announcements on start is stored.
  static const String showAnnouncementsStorageKey = 'showAnnouncements';

  /// Key under which the versions of the dismissed announcements are stored.
  static const String dismissedAnnouncementsStorageKey =
      'dismissedAnnouncements';

  /// Key under which the last known rights to share records are stored as
  /// json object.
  static const String shareStateStorageKey = 'shareState';

  /// Key under which the defaults of new share links are stored as json
  /// object.
  static const String shareDefaultsStorageKey = 'shareDefaults';

  /// Key under which the flag to continue the last playback is stored.
  static const String resumePlaybackStorageKey = 'resumePlayback';

  /// Key under which the last played record, its position and its playlist
  /// are stored as json object.
  static const String lastPlaybackStorageKey = 'lastPlayback';

  /// Key under which the theme mode chosen by the user is stored.
  static const String themeModeStorageKey = 'themeMode';

  /// Key under which the color palette chosen by the user is stored.
  static const String colorPaletteStorageKey = 'colorPalette';

  /// Key under which the language chosen by the user is stored.
  static const String languageStorageKey = 'language';

  /// Key under which is stored whether admins see the online status.
  static const String showOnlineStatusStorageKey = 'showOnlineStatus';

  /// Key under which the state of the backup of the personal settings on the
  /// server is stored.
  static const String settingsSyncStorageKey = 'settingsSync';

  /// Key under which is stored whether the server offered livestreams the
  /// last time it was asked.
  static const String showLivestreamsStorageKey = 'showLivestreams';

  /// Key under which the ids of the groups are stored, whose records and
  /// livestreams are hidden.
  static const String hiddenGroupsStorageKey = 'hiddenGroups';

  /// Private constructor of the service.
  SecureStorageService._();

  /// Returns the singleton instance of the [SecureStorageService].
  static SecureStorageService getInstance() {
    return _instance;
  }

  // Caching values in map for ios phones only, cause when app is inactive for
  // long time in background ios will lock the keychain, so we can not read or
  // write anything until the user restarts the app again.
  final Map<String, String?> _cache = {};

  /// Returns the value persisted under the given [key].
  Future<String?> get(String key) async {
    if (!Platform.isIOS) {
      return await _storage.read(
        key: key,
        iOptions: iOSOptions,
        aOptions: androidOptions,
      );
    }

    var cachedValue = _cache[key];
    if (cachedValue == null) {
      _cache[key] = await _readIOS(key);
    }
    return _cache[key];
  }

  // Since flutter_secure_storage 10 reads only match items with the configured
  // accessibility, items stored with another one are read without it and
  // migrated to the configured accessibility.
  Future<String?> _readIOS(String key) async {
    final value = await _storage.read(key: key, iOptions: iOSOptions);
    if (value != null) {
      return value;
    }

    final legacyValue = await _storage.read(
      key: key,
      iOptions: _anyAccessibilityOptions,
    );
    if (legacyValue != null &&
        await _storage.isCupertinoProtectedDataAvailable() == true) {
      await _migrateIOS(key, legacyValue);
    }
    return legacyValue;
  }

  // An item can only get another accessibility by deleting and adding it, so
  // it is restored with the default accessibility, if adding it fails.
  Future<void> _migrateIOS(String key, String value) async {
    try {
      await _storage.delete(key: key, iOptions: iOSOptions);
      await _storage.write(key: key, value: value, iOptions: iOSOptions);
    } on PlatformException {
      try {
        await _storage.write(
          key: key,
          value: value,
          iOptions: _anyAccessibilityOptions,
        );
      } on PlatformException {
        // The value stays cached for this session and is migrated again on
        // the next start, if it is still stored.
      }
    }
  }

  /// Returns a boolean, that indicates whether a value is persisted under
  /// the given [key] or not.
  Future<bool> has(String key) async {
    return (await get(key)) != null;
  }

  /// Stores the [value] under the given [key].
  Future<void> set(String key, String? value) async {
    if (Platform.isIOS) {
      _cache[key] = value;
    }
    try {
      return await _storage.write(
        key: key,
        value: value,
        iOptions: iOSOptions,
        aOptions: androidOptions,
      );
    } on PlatformException {
      if (!Platform.isIOS) {
        rethrow;
      }

      // An item stored with another accessibility blocks adding the new one.
      await _storage.delete(key: key, iOptions: iOSOptions);
      return await _storage.write(key: key, value: value, iOptions: iOSOptions);
    }
  }

  /// Returns the json object persisted under the given [key] or an empty map,
  /// if nothing or no valid json object is stored.
  Future<Map<String, dynamic>> getJson(String key) async {
    try {
      final value = jsonDecode(await get(key) ?? '{}');
      return value is Map<String, dynamic> ? value : {};
    } on FormatException {
      return {};
    }
  }

  /// Stores the json object [value] under the given [key]. Null deletes it.
  Future<void> setJson(String key, Map<String, dynamic>? value) {
    return set(key, value == null ? null : jsonEncode(value));
  }

  /// Deletes the value under the given [key] from the secure storage.
  Future<void> delete(String key) async {
    if (Platform.isIOS) {
      _cache.remove(key);
    }

    await _storage.delete(
      key: key,
      iOptions: iOSOptions,
      aOptions: androidOptions,
    );
  }

  /// Stores a new key to encrypt downloaded records, if none is stored yet.
  ///
  /// An existing key is kept, so records downloaded before stay playable.
  Future<void> ensureCryptoKey() async {
    if (await get(cryptoKey) == null) {
      await set(cryptoKey, XorEncryptor.generateKey().toString());
    }
  }

  /// Deletes all tokens and secure information except the skip intro flag.
  Future<void> clearTokens() async {
    await delete(accessTokenStorageKey);
    await delete(appKeyStorageKey);
    await delete(clientIdStorageKey);
    await delete(clientSecretStorageKey);
    await delete(rsaPrivateStorageKey);
    await delete(rsaPublicStorageKey);
    await delete(serverNameStorageKey);
    await delete(cryptoKey);
    await delete(hiddenGroupsStorageKey);
  }
}

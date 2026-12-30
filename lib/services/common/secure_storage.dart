import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';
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
  Future<String?> get(StorageKey key) async {
    if (!Platform.isIOS) {
      return await _storage.read(
        key: key.key,
        iOptions: iOSOptions,
        aOptions: androidOptions,
      );
    }

    var cachedValue = _cache[key.key];
    if (cachedValue == null) {
      _cache[key.key] = await _readIOS(key.key);
    }
    return _cache[key.key];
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
  Future<bool> has(StorageKey key) async {
    return (await get(key)) != null;
  }

  /// Stores the [value] under the given [key].
  Future<void> set(StorageKey key, String? value) async {
    if (Platform.isIOS) {
      _cache[key.key] = value;
    }
    try {
      return await _storage.write(
        key: key.key,
        value: value,
        iOptions: iOSOptions,
        aOptions: androidOptions,
      );
    } on PlatformException {
      if (!Platform.isIOS) {
        rethrow;
      }

      // An item stored with another accessibility blocks adding the new one.
      await _storage.delete(key: key.key, iOptions: iOSOptions);
      return await _storage.write(
        key: key.key,
        value: value,
        iOptions: iOSOptions,
      );
    }
  }

  /// Returns the json object persisted under the given [key] or an empty map,
  /// if nothing or no valid json object is stored.
  Future<Map<String, dynamic>> getJson(StorageKey key) async {
    try {
      final value = jsonDecode(await get(key) ?? '{}');
      return value is Map<String, dynamic> ? value : {};
    } on FormatException {
      return {};
    }
  }

  /// Stores the json object [value] under the given [key]. Null deletes it.
  Future<void> setJson(StorageKey key, Map<String, dynamic>? value) {
    return set(key, value == null ? null : jsonEncode(value));
  }

  /// Deletes the value under the given [key] from the secure storage.
  Future<void> delete(StorageKey key) async {
    if (Platform.isIOS) {
      _cache.remove(key.key);
    }

    await _storage.delete(
      key: key.key,
      iOptions: iOSOptions,
      aOptions: androidOptions,
    );
  }

  /// Returns whether the setting stored under the [key] is switched on; the
  /// [fallback], if it was never stored.
  Future<bool> getFlag(StorageKey key, {bool fallback = false}) async {
    final value = await get(key);
    return value == null ? fallback : value.toLowerCase() == 'true';
  }

  /// Stores whether the setting under the [key] is switched on.
  Future<void> setFlag(StorageKey key, bool value) =>
      set(key, value.toString());

  /// Stores a new key to encrypt downloaded records, if none is stored yet.
  ///
  /// An existing key is kept, so records downloaded before stay playable.
  Future<void> ensureCryptoKey() async {
    if (await get(StorageKey.crypto) == null) {
      await set(StorageKey.crypto, XorEncryptor.generateKey().toString());
    }
  }

  /// Deletes the registration with all its tokens and keys.
  Future<void> clearTokens() async {
    for (final key in StorageKey.values.where((key) => key.token)) {
      await delete(key);
    }
  }
}

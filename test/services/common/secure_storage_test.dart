import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:mml_app/types/common/storage_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final storage = SecureStorageService.getInstance();

  test('keeps the existing key of downloaded records', () async {
    FlutterSecureStorage.setMockInitialValues({StorageKey.crypto.key: '213'});

    await storage.ensureCryptoKey();

    expect(await storage.get(StorageKey.crypto), '213');
  });

  test('creates a key of downloaded records if none is stored', () async {
    FlutterSecureStorage.setMockInitialValues({});

    await storage.ensureCryptoKey();

    final key = int.parse((await storage.get(StorageKey.crypto))!);
    expect(key, inInclusiveRange(0, 255));
  });

  test('reads a setting never stored as its fallback', () async {
    FlutterSecureStorage.setMockInitialValues({'showOnlineStatus': 'false'});

    expect(await storage.getFlag(StorageKey.showOnlineStatus), isFalse);
    expect(await storage.getFlag(StorageKey.resumePlayback), isFalse);
    expect(
      await storage.getFlag(StorageKey.showAnnouncements, fallback: true),
      isTrue,
    );

    await storage.setFlag(StorageKey.resumePlayback, true);
    expect(await storage.get(StorageKey.resumePlayback), 'true');
  });

  test('removing the registration keeps the personal settings', () async {
    FlutterSecureStorage.setMockInitialValues({
      'a': 'token',
      'clientSecret': 'secret',
      'crypto': '7',
      'skipIntro': 'true',
      'themeMode': 'dark',
    });

    await storage.clearTokens();

    expect(await storage.get(StorageKey.accessToken), isNull);
    expect(await storage.get(StorageKey.clientSecret), isNull);
    expect(await storage.get(StorageKey.crypto), isNull);
    expect(await storage.get(StorageKey.skipIntro), 'true');
    expect(await storage.get(StorageKey.themeMode), 'dark');
  });

  test('keeps the stored values, when the key to read them fails', () {
    expect(storage.androidOptions.toMap()['resetOnError'], 'false');
  });

  test('a reset deletes all values', () async {
    FlutterSecureStorage.setMockInitialValues({'a': 'token', 'crypto': '7'});

    await storage.reset();

    expect(await storage.get(StorageKey.accessToken), isNull);
    expect(await storage.get(StorageKey.crypto), isNull);
  });

  test('the stored names of the keys stay those of older versions', () {
    expect(StorageKey.accessToken.key, 'a');
    expect(StorageKey.folderView.key, 'isFolderView');
    expect(
      StorageKey.values.where((key) => key.token).map((key) => key.key),
      unorderedEquals([
        'a',
        'appKey',
        'clientId',
        'clientSecret',
        'rsaPrivate',
        'rsaPublic',
        'serverName',
        'connectionKey',
        'crypto',
        'hiddenGroups',
        'clientName',
        'privacyConsent',
        'awaitingApproval',
      ]),
    );
  });
}

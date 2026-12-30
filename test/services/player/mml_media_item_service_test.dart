import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/l10n/mml_app_localizations_en.dart';
import 'package:mml_app/services/player/mml_media_item_service.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a page of the car starts after all items of the pages before', () {
    expect(
      MMLMediaItemService.offsetOf({
        MMLMediaConstants.extraPage: 2,
        MMLMediaConstants.extraPageSize: 30,
      }),
      60,
    );
    expect(MMLMediaItemService.offsetOf({MMLMediaConstants.extraPage: 1}), 100);
    expect(MMLMediaItemService.offsetOf(null), 0);
    expect(MMLMediaItemService.pageSizeOf(null), 100);
  });

  test('the categories to discover are sorted by their names', () async {
    FlutterSecureStorage.setMockInitialValues({
      StorageKey.accessToken.key: 'token',
    });
    PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'de.test',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    );
    final locales = AppLocalizationsEn();

    final items = await MMLMediaItemService.getInstance(locales)
        .getChildren(MMLMediaConstants.browseTabId);

    expect(
      [for (final item in items) (item.id, item.title, item.artUri?.path)],
      [
        (
          MMLMediaConstants.albumsDiscoverId,
          locales.albums,
          '/drawable/library_music',
        ),
        (
          MMLMediaConstants.artistsDiscoverId,
          locales.artists,
          '/drawable/artist',
        ),
        (
          MMLMediaConstants.genresDiscoverId,
          locales.genres,
          '/drawable/genres',
        ),
        (
          MMLMediaConstants.languagesDiscoverId,
          locales.languages,
          '/drawable/translate',
        ),
      ],
    );
    expect(items.every((item) => item.playable == false), isTrue);
  });
}

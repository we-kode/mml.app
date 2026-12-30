import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/records/album.dart';
import 'package:mml_app/services/records/artist.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/records/genre.dart';
import 'package:mml_app/services/records/language.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/records/record.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/services/common/secure_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mml_app/types/common/storage_key.dart';

/// Service, which offers the records, favorites and livestreams as media items
/// of the system, e.g. in Android Auto.
class MMLMediaItemService {
  /// Instance of the [MMLMediaItemService].
  static final MMLMediaItemService _instance = MMLMediaItemService._();

  String? _packageName;

  late AppLocalizations _locales;

  /// Private constructor of the service.
  MMLMediaItemService._();

  /// Returns the singleton instance of the [MMLMediaItemService].
  static MMLMediaItemService getInstance(AppLocalizations locales) {
    _instance._locales = locales;

    return _instance;
  }

  /// Returns the items below the item with the [parentMediaId], e.g. the ones
  /// of a tab. The [options] contain the page.
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) async {
    await _checkRegistration();

    var result = switch (parentMediaId) {
      AudioService.browsableRootId => _getRootTabs(),
      MMLMediaConstants.homeTabId => _getHomeMediaItems(),
      MMLMediaConstants.browseTabId => _getBrowsableCategoryMediaItems(),
      MMLMediaConstants.favoritesTabId => _page(
        options,
        PlaylistDBService.getInstance().getPlaylists,
        MMLMediaConstants.localRecordId,
      ),
      MMLMediaConstants.livestreamsTabId => _page(
        options,
        LivestreamService.getInstance().get,
        MMLMediaConstants.livestreamId,
      ),
      MMLMediaConstants.albumsDiscoverId => _page(
        options,
        AlbumService.getInstance().getAlbums,
        MMLMediaConstants.albumId,
        icon: 'library_music',
      ),
      MMLMediaConstants.artistsDiscoverId => _page(
        options,
        ArtistService.getInstance().getArtists,
        MMLMediaConstants.artistId,
        icon: 'artist',
      ),
      MMLMediaConstants.genresDiscoverId => _page(
        options,
        GenreService.getInstance().getGenres,
        MMLMediaConstants.genreId,
        icon: 'genres',
      ),
      MMLMediaConstants.languagesDiscoverId => _page(
        options,
        LanguageService.getInstance().getLanguages,
        MMLMediaConstants.languageId,
      ),
      _ => Future.value(<MediaItem>[]),
    };

    return result.catchError((e) {
      if (_isOffline(e)) {
        return [
          MediaItem(
            id: MMLMediaConstants.offlineId,
            title: _locales.offlineErrorTitle(_locales.appTitle),
            album: _locales.offlineError,
            playable: true,
            extras: {
              MMLMediaConstants.mediaSingleItemContentKey:
                  MMLMediaConstants.mediaPlayableContentValue,
            },
          ),
        ];
      }

      throw _unknownError;
    });
  }

  /// Returns the items found for the [query] with the filters used for them,
  /// see [searchRecords].
  Future<(List<MediaItem>, ID3TagFilter, String)> search(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    var searchResult = await searchRecords(query, extras);

    return (
      await _getMediaItems(searchResult.$1, icon: 'music_note'),
      searchResult.$2,
      searchResult.$3,
    );
  }

  static bool _isOffline(Object error) =>
      error is DioException && error.error is SocketException;

  PlatformException get _unknownError => PlatformException(
    code: MMLMediaConstants.errorCodeUnknownError,
    message: _locales.unknownError,
  );

  /// Returns the number of items per page requested by the [options].
  static int pageSizeOf(Map<String, dynamic>? options) =>
      options?[MMLMediaConstants.extraPageSize] ??
      MMLMediaConstants.defaultPageSize;

  /// Returns the number of items before the page requested by the [options].
  static int offsetOf(Map<String, dynamic>? options) =>
      (options?[MMLMediaConstants.extraPage] ?? MMLMediaConstants.defaultPage) *
      pageSizeOf(options);

  /// Returns the records found for the [query] with the filters used for them.
  /// An album, artist or genre in the [extras] replaces the text of the search.
  Future<(ModelList, ID3TagFilter, String)> searchRecords(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    await _checkRegistration();

    var filter = ID3TagFilter();
    var searchString = "";

    if (extras?.containsKey(MMLMediaConstants.extraAlbum) ?? false) {
      filter.albumNames = [extras![MMLMediaConstants.extraAlbum]];
    } else if (extras?.containsKey(MMLMediaConstants.extraArtist) ?? false) {
      filter.artistNames = [extras![MMLMediaConstants.extraArtist]];
    } else if (extras?.containsKey(MMLMediaConstants.extraGenre) ?? false) {
      filter.genreNames = [extras![MMLMediaConstants.extraGenre]];
    } else {
      searchString = query;
    }

    try {
      return (
        await RecordService.getInstance().getRecords(
          searchString,
          offsetOf(extras),
          pageSizeOf(extras),
          filter,
          RecordViewSettings(cover: true),
        ),
        filter,
        searchString,
      );
    } catch (e) {
      if (_isOffline(e)) {
        return (
          ModelList(
            [
              Record(
                recordId: MMLMediaConstants.offlineId,
                title: _locales.offlineErrorTitle(_locales.appTitle),
                album: _locales.offlineError,
                checksum: '',
              ),
            ],
            0,
            1,
          ),
          filter,
          searchString,
        );
      }

      throw _unknownError;
    }
  }

  Future<void> _checkRegistration() async {
    if (!(await SecureStorageService.getInstance().has(
      StorageKey.accessToken,
    ))) {
      throw PlatformException(
        code: MMLMediaConstants.errorCodeAuthenticationExpired,
        message: _locales.errorAuthenticationExpired(_locales.appTitle),
      );
    }
  }

  Future<List<MediaItem>> _getRootTabs() async {
    var tabs = [
      MediaItem(
        id: MMLMediaConstants.homeTabId,
        title: _locales.overview,
        artUri: await _iconUri('subscriptions'),
        playable: false,
      ),
      MediaItem(
        id: MMLMediaConstants.favoritesTabId,
        title: _locales.favorites,
        artUri: await _iconUri('playlist'),
        playable: false,
        extras: {
          MMLMediaConstants.mediaPlayableContentKey:
              MMLMediaConstants.mediaPlayableContentValue,
        },
      ),
      MediaItem(
        id: MMLMediaConstants.livestreamsTabId,
        title: _locales.livestreamShort,
        playable: false,
        artUri: await _iconUri('sensors'),
        extras: {
          MMLMediaConstants.mediaPlayableContentKey:
              MMLMediaConstants.mediaPlayableContentValue,
        },
      ),
      MediaItem(
        id: MMLMediaConstants.browseTabId,
        title: _locales.discover,
        artUri: await _iconUri('search'),
        playable: false,
      ),
    ];

    // Servers without livestreams fail the request, so the tab is hidden.
    var hasLivestreams = await LivestreamService.getInstance()
        .get(null, null, null)
        .then((livestreams) => livestreams.isNotEmpty, onError: (_) => false);
    if (!hasLivestreams) {
      tabs.removeWhere((x) => x.id == MMLMediaConstants.livestreamsTabId);
    }

    return tabs;
  }

  Future<List<MediaItem>> _getBrowsableCategoryMediaItems() async {
    final categories = {
      MMLMediaConstants.artistsDiscoverId: (_locales.artists, 'artist'),
      MMLMediaConstants.genresDiscoverId: (_locales.genres, 'genres'),
      MMLMediaConstants.albumsDiscoverId: (_locales.albums, 'library_music'),
      MMLMediaConstants.languagesDiscoverId: (_locales.languages, 'translate'),
    };
    final res = [
      for (final MapEntry(key: id, value: (title, icon)) in categories.entries)
        MediaItem(
          id: id,
          title: title,
          playable: false,
          artUri: await _iconUri(icon),
        ),
    ];

    res.sort((x, y) => x.title.compareTo(y.title));

    return res;
  }

  Future<List<MediaItem>> _getHomeMediaItems() async {
    final artists = ArtistService.getInstance();
    return [
      ...await _getMediaItems(
        await RecordService.getInstance().getRecords(
          null,
          0,
          10,
          null,
          RecordViewSettings(cover: true),
        ),
        group: _locales.newest,
        icon: 'music_note',
      ),
      ...await _getMediaItems(
        await artists.getNewestArtists(),
        idPrefix: MMLMediaConstants.artistId,
        group: _locales.newestArtists,
        icon: 'artist',
      ),
      ...await _getMediaItems(
        await artists.getCommonArtists(),
        idPrefix: MMLMediaConstants.artistId,
        group: _locales.commonArtists,
        icon: 'artist',
      ),
      ...await _getMediaItems(
        await GenreService.getInstance().getCommonGenres(),
        idPrefix: MMLMediaConstants.genreId,
        group: _locales.commonGenres,
        icon: 'genres',
      ),
    ];
  }

  Future<List<MediaItem>> _getMediaItems(
    ModelList models, {
    String? idPrefix,
    String? group,
    String? icon,
  }) async {
    if (models.isEmpty) {
      return [];
    }

    final defaultArtUri = icon == null ? null : await _iconUri(icon);
    return Future.wait(
      models.whereType<ModelBase>().map(
        (model) async => MediaItem(
          id: idPrefix != null
              ? '$idPrefix:${model.getIdentifier()}'
              : model.getIdentifier(),
          title: model.getDisplayDescription(),
          artUri: await model.getAvatarUri() ?? defaultArtUri,
          // offline livestreams can not be started from the car
          playable: model is! Livestream || model.state.isLive,
          extras: group == null ? null : {MMLMediaConstants.groupTitle: group},
          album: model is Record ? model.album : null,
          genre: model is Record ? model.genre : null,
          artist: model is Livestream
              ? (model.state.isLive ? null : _locales.livestreamOffline)
              : model is Record
              ? model.artist
              : null,
          duration: model is Record && model is! Livestream
              ? Duration(
                  milliseconds: ((model as Record?)?.duration ?? 0).toInt(),
                )
              : null,
        ),
      ),
    );
  }

  // The page of the [options] of a list as items, whose ids start with the
  // [idPrefix]. Items without a picture show the [icon].
  Future<List<MediaItem>> _page(
    Map<String, dynamic>? options,
    Future<ModelList> Function(String? filter, int? offset, int? take) load,
    String idPrefix, {
    String? icon,
  }) async => _getMediaItems(
    await load(null, offsetOf(options), pageSizeOf(options)),
    idPrefix: idPrefix,
    icon: icon,
  );

  Future<Uri> _iconUri(String name) async {
    _packageName ??= (await PackageInfo.fromPlatform()).packageName;

    return Uri.parse('android.resource://$_packageName/drawable/$name');
  }
}

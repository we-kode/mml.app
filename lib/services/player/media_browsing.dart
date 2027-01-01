import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/player/mml_media_item_service.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/records/record.dart';

/// Lets the system browse, search and start the records, e.g. in Android Auto.
/// Errors are published in the playback state.
mixin MediaBrowsing on BaseAudioHandler {
  /// App localizations of the language the app uses.
  AppLocalizations get locales;

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) {
    return _loadMediaItems(
      () =>
          MMLMediaItemService.getInstance(locales)
              .getChildren(parentMediaId, options),
    );
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) async {
    if (mediaId == MMLMediaConstants.offlineId) {
      throw PlatformException(
        code: MMLMediaConstants.errorCodeUnknownError,
        message: locales.offlineErrorTitle(locales.appTitle),
      );
    }

    final tagFilter = ID3TagFilter();
    final record = await _recordOf(mediaId, tagFilter, extras);
    if (record != null) {
      await PlayerService.getInstance().play(record, '', tagFilter);
    }
  }

  // The record of the item with the [mediaId]. For a genre, album, artist or
  // language it is the first one of it, to which the [tagFilter] is set.
  Future<Record?> _recordOf(
    String mediaId,
    ID3TagFilter tagFilter,
    Map<String, dynamic>? extras,
  ) async {
    String idAfter(String prefix) => mediaId.replaceAll('$prefix:', '');

    if (mediaId.startsWith(MMLMediaConstants.localRecordId)) {
      final playlist = int.tryParse(idAfter(MMLMediaConstants.localRecordId));
      return (await PlaylistDBService.getInstance().getRecords(playlist ?? 0))
          .firstOrNull;
    }

    if (mediaId.startsWith(MMLMediaConstants.livestreamId)) {
      return LivestreamService.getInstance().getLivestream(
        idAfter(MMLMediaConstants.livestreamId),
      );
    }

    if (mediaId.startsWith(MMLMediaConstants.genreId)) {
      tagFilter.genres = [idAfter(MMLMediaConstants.genreId)];
    } else if (mediaId.startsWith(MMLMediaConstants.albumId)) {
      tagFilter.albums = [idAfter(MMLMediaConstants.albumId)];
    } else if (mediaId.startsWith(MMLMediaConstants.artistId)) {
      tagFilter.artists = [idAfter(MMLMediaConstants.artistId)];
    } else if (mediaId.startsWith(MMLMediaConstants.languageId)) {
      tagFilter.languages = [idAfter(MMLMediaConstants.languageId)];
    } else {
      return RecordService.getInstance().getRecord(mediaId);
    }

    final records = await RecordService.getInstance().getRecords(
      '',
      MMLMediaItemService.offsetOf(extras),
      MMLMediaItemService.pageSizeOf(extras),
      tagFilter,
      RecordViewSettings(cover: true),
    );
    return records.firstOrNull as Record?;
  }

  @override
  Future<void> playFromSearch(
    String query, [
    Map<String, dynamic>? extras,
  ]) async {
    var searchResult = await MMLMediaItemService.getInstance(locales)
        .searchRecords(query, extras);

    var tagFilter = searchResult.$2;
    var filter = searchResult.$3;

    var record = searchResult.$1.firstOrNull as Record?;

    if (record != null) {
      await PlayerService.getInstance().play(record, filter, tagFilter);
    }
  }

  @override
  Future<List<MediaItem>> search(String query, [Map<String, dynamic>? extras]) {
    return _loadMediaItems(
      () async => (await MMLMediaItemService.getInstance(
        locales,
      ).search(query, extras)).$1,
    );
  }

  // Android rejects errors sent for loaded media items and crashes the app,
  // so errors are published as playback state and an empty list is returned.
  Future<List<MediaItem>> _loadMediaItems(
    Future<List<MediaItem>> Function() load,
  ) async {
    try {
      final items = await load();
      _setBrowseError(null, null);
      return items;
    } on PlatformException catch (e) {
      _setBrowseError(int.tryParse(e.code), e.message);
    } catch (_) {
      _setBrowseError(
        int.parse(MMLMediaConstants.errorCodeUnknownError),
        locales.unknownError,
      );
    }
    return [];
  }

  // A running playback is not interrupted by errors while browsing.
  void _setBrowseError(int? code, String? message) {
    final state = playbackState.value;
    if (message == null) {
      if (state.processingState == AudioProcessingState.error) {
        playbackState.add(
          state.copyWith(
            processingState: AudioProcessingState.idle,
            errorCode: null,
            errorMessage: null,
          ),
        );
      }
      return;
    }

    if (state.playing) {
      return;
    }

    playbackState.add(
      state.copyWith(
        processingState: AudioProcessingState.error,
        errorCode: code ?? int.parse(MMLMediaConstants.errorCodeUnknownError),
        errorMessage: message,
      ),
    );
  }
}

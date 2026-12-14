import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/extensions/duration_double.dart';
import 'package:mml_app/gen/assets.gen.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/id3_tag_filter.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/livestreams/livestream_capabilities.dart';
import 'package:mml_app/models/local_record.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/record_view_settings.dart';
import 'package:mml_app/services/api.dart';
import 'package:mml_app/services/appearance.dart';
import 'package:mml_app/services/client.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/file.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/messenger.dart';
import 'package:mml_app/services/online_status.dart';
import 'package:mml_app/services/playback_statistics.dart';
import 'package:mml_app/services/player/mml_media_item_service.dart';
import 'package:mml_app/services/player/mml_audio_source.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/live/live_playback.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/record.dart';
import 'package:mml_app/services/secure_storage.dart';
import 'package:mml_app/types/live_playback_state.dart';
import 'package:mml_app/util/assets.dart';

/// Audio handler that interacts with the player background service and the
/// notification bar.
///
/// Should not be used directly. Instead the playback should be modified with
/// the [PlayerService].
class MMLAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  /// Wait before a livestream of a server before 4.1.0 is connected again
  /// after it ended.
  static const Duration legacyReconnectDelay = Duration(seconds: 2);

  /// [AudioPlayer] used to start  the native playback.
  AudioPlayer? _player;

  /// [ApiService] used to send requests to the server.
  final ApiService _apiService = ApiService.getInstance();

  /// [ClientService] used to refresh the token if necessary.
  final ClientService _clientService = ClientService.getInstance();

  /// Service the plays are reported to.
  final PlaybackStatisticsService _statistics =
      PlaybackStatisticsService.getInstance();

  /// [ID3TagFilter] set by the user.
  ID3TagFilter? _tagFilter;

  /// Filter set by the user.
  String? _filter;

  /// Currently played record.
  Record? currentRecord;

  /// The current seek position of the playback.
  double currentSeekPosition = 0.0;

  /// Position the player was prepared at without starting the playback. The
  /// start of the playback seeks there again, if the player lost the position.
  Duration? _preparedPosition;

  /// Bool, that indicates, whether shuffle is enabled or not.
  bool _shuffle = false;

  /// Indicates, that the source to be played is loading.
  bool _isLoading = false;

  int _session = 0;

  /// Repeat mode that is currently set.
  PlayerRepeatMode _repeat = PlayerRepeatMode.none;

  /// App localizations of the language the app uses.
  AppLocalizations get locales =>
      lookupAppLocalizations(AppearanceService.getInstance().resolvedLocale);

  final List<StreamSubscription> _subscriptions = [];

  bool _hasMediaControlsWithoutStop = false;

  static const MethodChannel _platform = MethodChannel('de.wekode.mml');

  bool _skipToPreviousReserved = false;

  /// Plays livestreams of servers, which deliver them in real time.
  final LivePlaybackService _live;

  /// Whether the current record is a livestream played by [_live].
  bool _isLive = false;

  /// Creates an instance of the [MMLAudioHandler] and initializes the
  /// listeners.
  MMLAudioHandler({@visibleForTesting LivePlaybackService? live})
    : _live = live ?? LivePlaybackService() {
    if (Platform.isAndroid) {
      DeviceInfoPlugin().androidInfo.then(
        (info) => _hasMediaControlsWithoutStop = info.version.sdkInt >= 33,
      );
    }
  }

  /// Stream with the current playback position.
  Stream<Duration> get positionStream => _isLive
      ? const Stream.empty()
      : _player?.positionStream ?? const Stream.empty();

  /// Stream with the current playback events.
  Stream<PlaybackEvent> get playbackEventStream => _isLive
      ? const Stream.empty()
      : _player?.playbackEventStream ?? const Stream.empty();

  /// Stream of the playing state of the player. It starts with the current
  /// state.
  Stream<bool> get playingStream => _isLive
      ? _live.states.map((_) => _live.intendsToPlay)
      : _player?.playingStream ?? const Stream.empty();

  /// Bool, that indicates, whether the record is playing or not. A livestream
  /// counts as playing, while the listener wants to listen.
  bool get isPlaying =>
      _isLive ? _live.intendsToPlay : _player?.playing ?? false;

  /// Indicates, that the source to be played is loading.
  bool get isLoading =>
      _isLoading || (_isLive && _live.state == LivePlaybackState.connecting);

  /// Whether a livestream waits until it sends again.
  bool get isWaiting => _isLive && _live.state == LivePlaybackState.waiting;

  /// Whether the livestream can not be received in this network, because the
  /// device supports no other way. It plays again by itself, when possible.
  bool get isUnreachable =>
      _isLive && _live.state == LivePlaybackState.unreachable;

  /// Time, by which a livestream played in real time is behind the received
  /// audio.
  Duration get liveDelay => _isLive ? _live.delay : Duration.zero;

  /// Shows the picture of the current livestream or null, while no picture is
  /// received.
  ValueListenable<Widget?> get liveVideo => _live.video;

  /// Whether the current livestream is played in real time and sends its
  /// loudness.
  bool get isLive => _isLive;

  /// Bool, that indicates, whether shuffle is enabled or not.
  bool get shuffle => _shuffle;

  /// The actual playback speed
  double get speed => _player?.speed ?? 1.0;

  /// Sets the [speed] of the playback.
  set speed(double speed) {
    _player?.setSpeed(speed);
  }

  /// Repeat mode that is currently set.
  PlayerRepeatMode get repeat => _repeat;

  /// Sets the given [filter].
  set filter(String? filter) => _filter = filter;

  /// Sets the given [filter].
  set tagFilter(ID3TagFilter? filter) => _tagFilter = filter;

  /// Sets the given [shuffle] mode.
  set shuffle(bool shuffle) {
    _shuffle = shuffle;
    _addPlaybackState();
  }

  /// Sets the given [repeat] mode.
  set repeat(PlayerRepeatMode repeat) {
    _repeat = repeat;
    _addPlaybackState();
  }

  /// Plays the given [record] starting at [startAt]. The record is only
  /// prepared and paused, if [autoPlay] is false.
  Future<void> playRecord(
    Record record, {
    Duration? startAt,
    bool autoPlay = true,
  }) async {
    if (_isLoading) {
      return;
    }
    _isLoading = true;
    currentRecord = record;
    final capabilities = record is Livestream
        ? await _liveCapabilities()
        : null;
    if (capabilities != null) {
      await _playLive(record as Livestream, capabilities, autoPlay);
      return;
    }

    if (_isLive) {
      _isLive = false;
      await _live.stop();
    }
    if (_player == null) {
      _initPlayer();
    }
    await _playCurrentRecord(startAt: startAt, autoPlay: autoPlay);
  }

  /// Returns the paths for listening in real time or null, if the server
  /// streams livestreams only over http.
  Future<LivestreamCapabilities?> _liveCapabilities() async {
    try {
      return await LivestreamService.getInstance().getCapabilities();
    } catch (_) {
      return null;
    }
  }

  /// Plays the [livestream] in real time. Breaks and an offline livestream do
  /// not end the playback, it waits until the livestream sends again.
  Future<void> _playLive(
    Livestream livestream,
    LivestreamCapabilities capabilities,
    bool autoPlay,
  ) async {
    final session = ++_session;
    final player = _player;
    _player = null;
    await _cancelSubscriptions();
    await player?.stop();
    await player?.dispose();
    _isLive = true;
    _subscriptions.add(_live.states.listen((_) => _liveStateChanged()));

    PlayerService.getInstance().onRecordChanged.add(currentRecord);
    final brightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;
    final artUri =
        await livestream.getAvatarUri() ??
        (await getImageFileFromAssets(
          brightness == Brightness.dark
              ? Assets.images.bgDark.path
              : Assets.images.bgLight.path,
        )).uri;
    if (session != _session) {
      return;
    }

    mediaItem.add(
      MediaItem(
        id: livestream.recordId!,
        title: livestream.title ?? locales.unknown,
        artUri: artUri,
      ),
    );
    _statistics.start(currentRecord);
    _isLoading = false;
    await _live.play(livestream, capabilities, autoPlay: autoPlay);
  }

  /// Publishes the state of the livestream to the notification and the
  /// player.
  void _liveStateChanged() {
    final playing = _live.state == LivePlaybackState.playing;
    _statistics.setPlaying(playing);
    OnlineStatusService.getInstance().setListening(playing);
    final item = mediaItem.value;
    if (item != null) {
      final waiting = isWaiting
          ? locales.livestreamWaiting
          : isUnreachable
          ? locales.livestreamUnreachable
          : null;
      if (item.artist != waiting) {
        mediaItem.add(item.copyWith(artist: waiting));
      }
    }
    _addPlaybackState();
    PlayerService.getInstance().playerState?.update();
  }

  /// Creates new instance of the [AudioPlayer], if player not exists yet.
  void _initPlayer() {
    // Outside release builds the proxy streams through MMLHttpOverrides, which
    // accepts self-signed certificates of development servers.
    _player ??= AudioPlayer(useProxyForRequestHeaders: !kReleaseMode);
    _initializeListeners();
  }

  @override
  Future<void> play() async {
    if (_isLive) {
      return _live.resume();
    }

    final player = _player;
    final prepared = _preparedPosition;
    _preparedPosition = null;
    if (player != null &&
        prepared != null &&
        (player.position - prepared).abs() > const Duration(seconds: 1)) {
      await player.seek(prepared);
    }

    return player?.play();
  }

  @override
  Future<void> pause() async => _isLive ? _live.pause() : _player?.pause();

  @override
  Future<void> stop() async {
    final player = _player;
    _player = null;
    _session++;
    _isLoading = false;
    await _cancelSubscriptions();
    if (_isLive) {
      _isLive = false;
      await _live.stop();
    }
    unawaited(_statistics.finish());
    unawaited(OnlineStatusService.getInstance().setListening(false));
    await player?.stop();
    await player?.dispose();

    // Android detaches the notification from the foreground service
    // asynchronously and ignores its removal until then.
    playbackState.add(playbackState.value.copyWith(playing: false));
    await Future.delayed(const Duration(milliseconds: 500));
    if (_player != null) {
      return;
    }

    playbackState.add(
      playbackState.value.copyWith(processingState: AudioProcessingState.idle),
    );
    await PlayerService.getInstance().closePlayer(stopAudioHandler: false);
  }

  @override
  Future<void> onNotificationDeleted() => stop();

  @override
  Future<void> onTaskRemoved() async {
    if (!isPlaying) {
      await stop();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    _preparedPosition = null;
    return _player?.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    await _skipTo("next");
  }

  @override
  Future<void> skipToPrevious() async {
    await _skipTo("previous");
  }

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

    Record? record;
    var tagFilter = ID3TagFilter();
    var filter = "";

    if (mediaId.startsWith(MMLMediaConstants.localRecordId)) {
      record = (await PlaylistDBService.getInstance().getRecords(
        int.tryParse(
              mediaId.replaceAll('${MMLMediaConstants.localRecordId}:', ''),
            ) ??
            0,
      )).firstOrNull;
    } else if (mediaId.startsWith(MMLMediaConstants.livestreamId)) {
      record = await LivestreamService.getInstance().getLivestream(
        mediaId.replaceAll('${MMLMediaConstants.livestreamId}:', ''),
      );
    } else {
      if (mediaId.startsWith(MMLMediaConstants.genreId)) {
        tagFilter.genres = [
          mediaId.replaceAll('${MMLMediaConstants.genreId}:', ''),
        ];
      } else if (mediaId.startsWith(MMLMediaConstants.albumId)) {
        tagFilter.albums = [
          mediaId.replaceAll('${MMLMediaConstants.albumId}:', ''),
        ];
      } else if (mediaId.startsWith(MMLMediaConstants.artistId)) {
        tagFilter.artists = [
          mediaId.replaceAll('${MMLMediaConstants.artistId}:', ''),
        ];
      } else if (mediaId.startsWith(MMLMediaConstants.languageId)) {
        tagFilter.languages = [
          mediaId.replaceAll('${MMLMediaConstants.languageId}:', ''),
        ];
      } else {
        record = await RecordService.getInstance().getRecord(mediaId);
      }

      record ??=
          (await RecordService.getInstance().getRecords(
                filter,
                extras != null &&
                        extras.containsKey(MMLMediaConstants.extraPage)
                    ? extras[MMLMediaConstants.extraPage]
                    : MMLMediaConstants.defaultPage,
                extras != null &&
                        extras.containsKey(MMLMediaConstants.extraPageSize)
                    ? extras[MMLMediaConstants.extraPageSize]
                    : MMLMediaConstants.defaultPageSize,
                tagFilter,
                RecordViewSettings(
                  genre: true,
                  album: true,
                  cover: true,
                  language: true,
                  tracknumber: true,
                ),
              )).firstOrNull
              as Record?;
    }

    if (record != null) {
      await PlayerService.getInstance().play(record, filter, tagFilter);
    }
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

  /// Refreshes the access token and updates the headers of the audio source.
  /// Necessary if the token expires during playback.
  Future<void> refreshToken() async {
    if (_isLive || _player == null) {
      return;
    }

    var duration = currentSeekPosition.asDuration();
    await _clientService.refreshToken();

    var baseUrl = await _apiService.getBaseUrl();
    var headers = await _apiService.getHeaders();

    final url = currentRecord is Livestream
        ? '${baseUrl}v2.0/media/livestream/stream/${currentRecord!.recordId}'
        : '${baseUrl}v2.0/media/stream/${currentRecord!.recordId}.mp3';
    await _player!.setUrl(url, headers: headers, initialPosition: duration);
  }

  /// Initializes the listeners to handle errors, show notifications and skip to
  /// the next record on playback end.
  void _initializeListeners() {
    _cancelSubscriptions();
    _subscriptions.addAll([
      _player!.playbackEventStream.listen((PlaybackEvent event) {
        _addPlaybackState();
      }, onError: (Object e, StackTrace st) {}),
      _player!.playingStream.listen((playing) {
        _addPlaybackState();
        _statistics.setPlaying(playing);
        OnlineStatusService.getInstance().setListening(playing);
      }),
      _player!.playerStateStream.listen((event) {
        if (event.processingState != ProcessingState.completed) {
          return;
        }

        // A livestream of a server before 4.1.0 ends, when its source sends
        // nothing for a while; it is connected again instead of skipped.
        if (currentRecord is Livestream) {
          _reconnectLegacyLivestream();
          return;
        }

        _statistics.finish(completed: true);
        skipToNext();
      }),
    ]);
  }

  Future<void> _cancelSubscriptions() async {
    final subscriptions = List.of(_subscriptions);
    _subscriptions.clear();
    await Future.wait(subscriptions.map((s) => s.cancel()));
  }

  @override
  Future customAction(String name, [Map<String, dynamic>? extras]) async {
    switch (name) {
      case MMLMediaConstants.customActionStop:
        await stop();
        break;
      case MMLMediaConstants.customActionShuffle:
        PlayerService.getInstance().shuffle = !shuffle;
        break;
      case MMLMediaConstants.customActionRepeat:
        var nextModeIndex =
            (_repeat.index + 1) % PlayerRepeatMode.values.length;
        PlayerService.getInstance().repeat =
            PlayerRepeatMode.values[nextModeIndex];
        break;
    }

    return super.customAction(name, extras);
  }

  /// Index of the close control in the media controls of Android 13+. During
  /// shuffle the system shows the repeat action in the place of the missing
  /// previous action, so shuffle comes before close.
  @visibleForTesting
  int get closeControlIndex => _shuffle && currentRecord is! Livestream ? 2 : 1;

  /// Adds or updates the current playback notification message.
  void _addPlaybackState() {
    _reserveSkipToPrevious(
      _hasMediaControlsWithoutStop && currentRecord is Livestream,
    );
    if (_isLive) {
      _addLivePlaybackState();
      return;
    }

    if (_player == null) {
      return;
    }

    final playing = _player!.playing;

    List<MediaControl> controls = [
      MediaControl.custom(
        androidIcon: repeat == PlayerRepeatMode.all
            ? 'drawable/repeat_on'
            : repeat == PlayerRepeatMode.one
            ? 'drawable/repeat_one_on'
            : 'drawable/repeat',
        label: locales.repeat,
        name: MMLMediaConstants.customActionRepeat,
      ),
      MediaControl.custom(
        androidIcon: !_shuffle ? 'drawable/shuffle' : 'drawable/shuffle_on',
        label: locales.shuffle,
        name: MMLMediaConstants.customActionShuffle,
      ),
    ];
    List<int> compatIndices = [0, 2];

    if (!_shuffle && currentRecord is! Livestream) {
      controls.add(MediaControl.skipToPrevious);
      compatIndices = [0, 1, 3];
    }

    if (currentRecord is! Livestream) {
      controls.addAll([
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
        MediaControl.skipToNext,
      ]);
    } else {
      controls = [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ];
      compatIndices = [0, 1];
    }

    // Android 13+ media controls ignore MediaControl.stop and show only the
    // first custom actions, so close follows the action shown before it.
    if (_hasMediaControlsWithoutStop) {
      controls.remove(MediaControl.stop);
      controls.insert(
        closeControlIndex,
        MediaControl.custom(
          androidIcon: 'drawable/close',
          label: locales.stop,
          name: MMLMediaConstants.customActionStop,
        ),
      );
    }

    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: compatIndices,
        processingState: const {
          ProcessingState.idle: AudioProcessingState.loading,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player!.processingState]!,
        playing: playing,
        updatePosition: _player!.position,
        bufferedPosition: _player!.bufferedPosition,
        speed: _player!.speed,
        queueIndex: _player!.currentIndex,
      ),
    );
  }

  /// Handles errors during playback and refreshes the token if necessary.
  Future<bool> _handleError(Object error) async {
    final session = _session;
    try {
      await _clientService.refreshToken();
      if (session != _session) {
        return false;
      }

      return await _setPlayerSource(isRetry: true);
    } catch (e) {
      _errorOnLoadingRecord();
      return false;
    }
  }

  /// Plays the [currentRecord].
  Future<void> _playCurrentRecord({
    Duration? startAt,
    bool autoPlay = true,
  }) async {
    final session = _session;
    var success = await _setPlayerSource(initialPosition: startAt);
    if (session != _session) {
      return;
    }

    PlayerService.getInstance().playerState?.update();
    if (!success) {
      return;
    }

    _statistics.start(currentRecord);
    _statistics.setPlaying(isPlaying);

    _preparedPosition = null;
    if (startAt != null) {
      currentSeekPosition = startAt.inMilliseconds.toDouble();
      // A source, which is not loaded yet, starts at its initial position, a
      // seek would discard it.
      if (_player!.processingState != ProcessingState.idle) {
        await _player!.seek(startAt);
        if (session != _session) {
          return;
        }
      }
      _preparedPosition = autoPlay ? null : startAt;
    }

    final brightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;
    final isDarkMode = brightness == Brightness.dark;
    final bgImageUri =
        await currentRecord?.getAvatarUri() ??
        (await getImageFileFromAssets(
          !isDarkMode ? Assets.images.bgLight.path : Assets.images.bgDark.path,
        )).uri;
    if (session != _session) {
      return;
    }

    PlayerService.getInstance().onRecordChanged.add(currentRecord);
    mediaItem.add(
      MediaItem(
        id: currentRecord!.recordId!,
        album: currentRecord?.album,
        title: currentRecord?.title ?? locales.unknown,
        artist: currentRecord?.artist,
        genre: currentRecord?.genre,
        artUri: bgImageUri,
        duration: Duration(
          milliseconds: (currentRecord?.duration ?? 0).toInt(),
        ),
      ),
    );

    if (autoPlay) {
      _player!.play();
    }
  }

  /// Skips the playback in the given [direction] to the next or
  /// previous record.
  Future<void> _skipTo(String direction) async {
    if (_isLoading) {
      return;
    }

    unawaited(_statistics.finish(skipped: true));
    if (repeat == PlayerRepeatMode.one) {
      _player!.seek(Duration.zero);
      _statistics.start(currentRecord);
      _statistics.setPlaying(isPlaying);
      return;
    }

    _isLoading = true;
    final session = _session;
    Record? record = await getRecord(direction);
    if (session != _session) {
      return;
    }

    if (record != null) {
      currentRecord = record;
      await _playCurrentRecord();
    } else {
      await stop();
    }
  }

  /// Returns next or previous record in range depending on [direction] to be played.
  Future<Record?> getRecord(String direction) async {
    if (currentRecord is LocalRecord) {
      var record = await PlaylistDBService.getInstance().next(
        currentRecord!.recordId!,
        (currentRecord! as LocalRecord).playlist.id!,
        repeat: repeat == PlayerRepeatMode.all,
        reverse: direction == 'previous',
        shuffle: shuffle,
      );
      _isLoading = record != null;
      return record;
    }

    var params = <String, dynamic>{};
    params['repeat'] = repeat == PlayerRepeatMode.all;
    params['shuffle'] = _shuffle;

    if (_filter != null) {
      params['filter'] = _filter;
    }

    try {
      var response = await _apiService.request(
        '/media/stream/$direction/${currentRecord!.recordId!}',
        queryParameters: params,
        data: _tagFilter != null ? _tagFilter!.toJson() : {},
        options: Options(method: 'POST', extra: {ApiService.retryKey: true}),
      );

      if (response.data != null) {
        return Record.fromJson(response.data);
      }
    } catch (e) {
      // Catch all errors and stop playing afterwards.
    }

    _isLoading = false;
    return null;
  }

  /// Sets the source format of the player depending on the record type to be played.
  /// The playback starts at the [initialPosition], if it is set.
  Future<bool> _setPlayerSource({
    bool isRetry = false,
    Duration? initialPosition,
  }) async {
    if (currentRecord == null) {
      await PlayerService.getInstance().closePlayer();
      return false;
    }

    final session = _session;
    if (isRetry) {
      final player = _player;
      await player?.stop();
      await player?.dispose();
      if (session != _session) {
        return false;
      }

      _player = null;
      _initPlayer();
      _player!.seek(Duration.zero);
      PlayerService.getInstance().initializeListeners();
    }

    if (currentRecord is LocalRecord) {
      File file;
      try {
        file = await FileService.getInstance().getFile(currentRecord!);
      } catch (e) {
        if (session == _session) {
          await PlayerService.getInstance().closePlayer();
        }
        return false;
      }

      final cryptKey = await SecureStorageService.getInstance().get(
        SecureStorageService.cryptoKey,
      );
      if (session != _session) {
        return false;
      }

      try {
        await _player!.setAudioSource(
          MMLAudioSource(file, int.parse(cryptKey!)),
          // A source starting at a position is loaded at once, because just_audio
          // starts sources, which are not loaded yet, at the beginning.
          preload: initialPosition != null,
          initialPosition: initialPosition,
        );
        _isLoading = false;
        return true;
      } catch (e) {
        if (session != _session) {
          return false;
        }

        if (isRetry) {
          _errorOnLoadingRecord();
          return false;
        }

        return _setPlayerSource(
          isRetry: true,
          initialPosition: initialPosition,
        );
      }
    }

    var baseUrl = await _apiService.getBaseUrl();
    var headers = await _apiService.getHeaders();
    if (session != _session) {
      return false;
    }

    try {
      final url = currentRecord is Livestream
          ? '${baseUrl}v2.0/media/livestream/stream/${currentRecord!.recordId}'
          : '${baseUrl}v2.0/media/stream/${currentRecord!.recordId}.mp3';
      await _player!.setUrl(url, headers: headers);
      _isLoading = false;
    } catch (e) {
      if (session != _session) {
        return false;
      }

      if (isRetry) {
        _errorOnLoadingRecord();
        return false;
      }

      return _handleError(e);
    }

    return true;
  }

  /// Connects a livestream of a server before 4.1.0 again after a short
  /// wait, while it is still the current record.
  Future<void> _reconnectLegacyLivestream() async {
    final session = _session;
    await Future.delayed(legacyReconnectDelay);
    if (session == _session && currentRecord is Livestream && _player != null) {
      await _setPlayerSource(isRetry: true);
      if (session == _session) {
        await _player?.play();
      }
    }
  }

  /// Keeps the slot of the previous action of the Android 13+ media controls
  /// free while [reserved], so close is shown right of play like for records
  /// instead of in that slot.
  void _reserveSkipToPrevious(bool reserved) {
    if (reserved == _skipToPreviousReserved) {
      return;
    }

    _skipToPreviousReserved = reserved;
    _platform
        .invokeMethod<void>('reserveSkipToPrevious', reserved)
        .then((_) => _addPlaybackState(), onError: (_) {});
  }

  /// Publishes the state of the livestream played in real time.
  void _addLivePlaybackState() {
    final playing = _live.intendsToPlay;
    final controls = [
      if (playing) MediaControl.pause else MediaControl.play,
      if (_hasMediaControlsWithoutStop)
        MediaControl.custom(
          androidIcon: 'drawable/close',
          label: locales.stop,
          name: MMLMediaConstants.customActionStop,
        )
      else
        MediaControl.stop,
    ];
    playbackState.add(
      playbackState.value.copyWith(
        controls: controls,
        systemActions: const {},
        androidCompactActionIndices: const [0, 1],
        processingState: switch (_live.state) {
          LivePlaybackState.idle => AudioProcessingState.idle,
          LivePlaybackState.connecting => AudioProcessingState.loading,
          LivePlaybackState.waiting ||
          LivePlaybackState.unreachable => AudioProcessingState.buffering,
          LivePlaybackState.playing ||
          LivePlaybackState.paused => AudioProcessingState.ready,
        },
        playing: playing,
        updatePosition: Duration.zero,
        bufferedPosition: Duration.zero,
        speed: 1,
      ),
    );
  }

  Future<void> _errorOnLoadingRecord() async {
    await stop();
    final ms = MessengerService.getInstance();
    ms.showMessage(ms.notReachableRecord);
  }
}

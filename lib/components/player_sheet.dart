import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/similar_records_sheet.dart';
import 'package:mml_app/components/transcript_sheet.dart';
import 'package:mml_app/components/live_level_rings.dart';
import 'package:mml_app/components/live_video_player.dart';
import 'package:mml_app/extensions/duration_double.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/local_record.dart';
import 'package:mml_app/services/transcript.dart';
import 'package:mml_app/services/player/live/live_levels.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/services/playlist.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/share_link.dart';
import 'package:mml_app/views/livestreams/video_fullscreen.dart';
import 'package:provider/provider.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Player sheet shown in the bottom sheet bar.
class PlayerSheet extends StatefulWidget {
  /// Initializes the player sheet.
  const PlayerSheet({super.key});

  @override
  PlayerSheetState createState() => PlayerSheetState();
}

/// State of the player sheet.
class PlayerSheetState extends State<PlayerSheet>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  /// Controller used to animate the play/pause button.
  late AnimationController _controller;

  late final LiveLevels _levels = LiveLevels(
    this,
    () => PlayerService.getInstance().playerState?.liveDelay ?? Duration.zero,
  );

  final TapGestureRecognizer _speedRecognizer = TapGestureRecognizer()
    ..onTap = () => PlayerService.getInstance().speedUp();

  String? _favoriteRecordId;

  Route<void>? _fullscreen;

  Future<bool>? _favoriteFuture;

  Future<bool> _isFavorite(String? recordId) {
    if (_favoriteFuture == null || _favoriteRecordId != recordId) {
      _favoriteRecordId = recordId;
      _favoriteFuture = PlaylistService.getInstance().isFavorite(recordId);
    }

    return _favoriteFuture!;
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    WidgetsBinding.instance.addObserver(this);
    PlayerService.getInstance().playerState?.addListener(_updateLevels);
    _updateLevels();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _updateLevels();

  // the loudness is only received while it is shown
  void _updateLevels() {
    final state = PlayerService.getInstance().playerState;
    final record = state?.currentRecord;
    final foreground =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    _levels.listen(
      foreground &&
              state != null &&
              state.isLive &&
              state.isPlaying &&
              record is Livestream
          ? record.recordId
          : null,
    );
  }

  @override
  void dispose() {
    // the full screen ends with the player
    final fullscreen = _fullscreen;
    if (fullscreen != null && fullscreen.isCurrent) {
      fullscreen.navigator?.removeRoute(fullscreen);
    }
    PlayerService.getInstance().playerState?.removeListener(_updateLevels);
    WidgetsBinding.instance.removeObserver(this);
    _levels.dispose();
    _controller.dispose();
    _speedRecognizer.dispose();
    super.dispose();
  }

  /// Height below which the compact layout is used, e.g. phones in landscape.
  static const double _compactHeight = 500;

  /// Height of the sheet without the picture of a livestream.
  static const double _height = 200;

  /// Horizontal space around the content of the sheet.
  static const double _padding = 25;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlayerService.getInstance().playerState,
      builder: (BuildContext context, _) {
        final record = context.watch<PlayerState>().currentRecord;
        final video = record is Livestream && record.hasVideo;
        final size = MediaQuery.sizeOf(context);
        final compact = size.height < _compactHeight;
        // a livestream with video shows only its picture with the controls as
        // overlay
        final height = !video
            ? _height
            : compact
            ? size.height * 0.6
            : (size.width - 16) * 9 / 16 + 16;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: kElevationToShadow[10],
          ),
          constraints: BoxConstraints(maxHeight: height, minHeight: 0.0),
          child: video
              ? _videoLayout()
              : compact
              ? _compactLayout()
              : _defaultLayout(),
        );
      },
    );
  }

  Widget _defaultLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.max,
          children: _actions(),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _padding, right: _padding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              Flexible(fit: FlexFit.tight, flex: 8, child: _title()),
              const Spacer(),
              _time(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 25, right: 25),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [_artist(), const Spacer(), _speed()],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [Expanded(child: _slider())],
          ),
        ),
        Row(mainAxisSize: MainAxisSize.min, children: _controls(rings: true)),
      ],
    );
  }

  Widget _compactLayout() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 25),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [_title(), _artist()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [_time(), _speed()],
                ),
              ),
              ..._actions(),
            ],
          ),
        ),
        Row(
          children: [
            ..._controls(),
            Expanded(child: _slider()),
          ],
        ),
      ],
    );
  }

  Widget _videoLayout() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Center(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _videoPlayer(fullscreen: false),
          ),
        ),
      ),
    );
  }

  // picture of the livestream with title and controls as overlay
  Widget _videoPlayer({required bool fullscreen}) {
    final state = PlayerService.getInstance().playerState!;
    final navigator = Navigator.of(context, rootNavigator: true);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => LiveVideoPlayer(
        video: state.liveVideo,
        placeholder: _placeholder(state),
        title: state.currentRecord?.title ?? '',
        playing: state.isPlaying,
        fullscreen: fullscreen,
        onPlayPause: () => state.isPlaying
            ? PlayerService.getInstance().pause()
            : PlayerService.getInstance().resume(),
        onClose: () {
          if (fullscreen) {
            navigator.pop();
          }
          PlayerService.getInstance().closePlayer();
        },
        onFullscreen: () {
          if (fullscreen) {
            navigator.pop();
          } else {
            _fullscreen = MaterialPageRoute<void>(
              builder: (_) =>
                  VideoFullscreen(child: _videoPlayer(fullscreen: true)),
            );
            navigator.push(_fullscreen!);
          }
        },
      ),
    );
  }

  // shown without picture: the loudness and why nothing is shown
  Widget _placeholder(PlayerState state) {
    final locales = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LiveLevelRings(
            frame: _levels.frame,
            child: const Icon(Symbols.videocam, size: 36),
          ),
          if (state.isWaiting)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(locales.livestreamWaiting),
            ),
          if (state.isUnreachable)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _unreachable(),
            ),
        ],
      ),
    );
  }

  List<Widget> _actions() {
    return [
      Consumer<PlayerState>(
        builder: (context, state, child) {
          final record = state.currentRecord;
          if (record == null || record is LocalRecord || record is Livestream) {
            return Container();
          }

          final locales = AppLocalizations.of(context)!;
          return ValueListenableBuilder<bool>(
            valueListenable: TranscriptService.getInstance().supported,
            builder: (context, supported, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (record.hasTranscript)
                  IconButton(
                    iconSize: 24,
                    padding: EdgeInsets.zero,
                    tooltip: locales.showTranscript,
                    onPressed: () => TranscriptSheet.show(context, record),
                    icon: const Icon(Symbols.lyrics),
                  ),
                if (supported)
                  IconButton(
                    iconSize: 24,
                    padding: EdgeInsets.zero,
                    tooltip: locales.similarRecords,
                    onPressed: () => SimilarRecordsSheet.show(context, record),
                    icon: const Icon(Symbols.library_music),
                  ),
              ],
            ),
          );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is LocalRecord ||
                  state.currentRecord is Livestream
              ? Container()
              : ValueListenableBuilder<bool>(
                  valueListenable: ShareService.getInstance().supported,
                  builder: (context, supported, _) => supported
                      ? IconButton(
                          iconSize: 24,
                          padding: EdgeInsets.zero,
                          tooltip: AppLocalizations.of(context)!.sharePlayLink,
                          onPressed: () => ShareLinkService.getInstance()
                              .shareRecord(context),
                          icon: const Icon(Symbols.dataset_linked),
                        )
                      : const SizedBox.shrink(),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return PlayerService.getInstance().playerState?.currentRecord
                      is LocalRecord ||
                  state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    await PlaylistService.getInstance().downloadRecords([
                      PlayerService.getInstance().playerState?.currentRecord,
                    ], context);
                    if (mounted) {
                      setState(() => _favoriteFuture = null);
                    }
                  },
                  icon: FutureBuilder<bool>(
                    future: _isFavorite(
                      PlayerService.getInstance()
                          .playerState
                          ?.currentRecord
                          ?.recordId,
                    ),
                    builder: (context, snapshot) {
                      return snapshot.hasData && (snapshot.data ?? false)
                          ? const Icon(Symbols.star, fill: 1)
                          : const Icon(Symbols.star);
                    },
                  ),
                );
        },
      ),
      IconButton(
        constraints: const BoxConstraints.tightFor(width: 24, height: 24),
        padding: EdgeInsets.zero,
        onPressed: () {
          PlayerService.getInstance().closePlayer();
        },
        icon: const Icon(Symbols.close),
      ),
    ];
  }

  Widget _title() {
    return Consumer<PlayerState>(
      builder: (context, state, child) {
        return Tooltip(
          message:
              state.currentRecord?.title ??
              AppLocalizations.of(context)!.unknown,
          triggerMode: TooltipTriggerMode.tap,
          child: Text(
            state.currentRecord?.title ?? AppLocalizations.of(context)!.unknown,
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  Widget _time() {
    return Consumer<PlayerState>(
      builder: (context, state, child) {
        return state.currentRecord is Livestream
            ? const Icon(Symbols.sensors)
            : ValueListenableBuilder<double>(
                valueListenable: state.position,
                builder: (context, position, _) => Text(
                  "${position.asFormattedDuration()}/${state.currentRecord?.duration?.asFormattedDuration()}",
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
      },
    );
  }

  Widget _artist() {
    return Consumer<PlayerState>(
      builder: (context, state, child) {
        return state.currentRecord is Livestream
            ? Container()
            : Text(
                state.currentRecord?.artist ??
                    AppLocalizations.of(context)!.unknown,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
      },
    );
  }

  Widget _speed() {
    return Consumer<PlayerState>(
      builder: (context, state, child) {
        return state.currentRecord is Livestream
            ? Container()
            : RichText(
                textAlign: TextAlign.right,
                text: TextSpan(
                  text: "${state.speed}x",
                  style: Theme.of(context).textTheme.bodySmall,
                  recognizer: _speedRecognizer,
                ),
              );
      },
    );
  }

  Widget _slider() {
    return Consumer<PlayerState>(
      builder: (context, state, child) {
        return state.currentRecord is Livestream
            ? Center(
                child: SizedBox.fromSize(
                  size: const Size(256, 64),
                  child: state.isWaiting
                      ? Center(
                          child: Text(
                            AppLocalizations.of(context)!.livestreamWaiting,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : state.isUnreachable
                      ? _unreachable()
                      : null,
                ),
              )
            : ValueListenableBuilder<double>(
                valueListenable: state.position,
                builder: (context, position, _) => Slider(
                  value: position,
                  min: 0,
                  max: state.currentRecord?.duration ?? 0,
                  onChanged: (value) {
                    PlayerService.getInstance().seek(value);
                  },
                  onChangeStart: (value) {
                    PlayerService.getInstance().startSeekDrag();
                  },
                  onChangeEnd: (value) {
                    PlayerService.getInstance().seek(
                      value,
                      updatePlayerSeek: true,
                    );
                  },
                ),
              );
      },
    );
  }

  // explains, that the network and not the app keeps the livestream away
  Widget _unreachable() {
    final locales = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            locales.livestreamUnreachable,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: locales.livestreamUnreachableWhy,
          icon: const Icon(Symbols.info),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(locales.livestreamUnreachable),
              content: Text(locales.livestreamUnreachableHint),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(locales.close),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _controls({bool rings = false}) {
    return [
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    PlayerService.getInstance().shuffle = !state.shuffle;
                  },
                  iconSize: 24,
                  icon: Icon(
                    state.shuffle
                        ? Symbols.shuffle_on_rounded
                        : Symbols.shuffle_rounded,
                  ),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: state.shuffle || state.isLoading
                      ? null
                      : () => PlayerService.getInstance().playPrevious(),
                  iconSize: 32,
                  icon: const Icon(Symbols.skip_previous_rounded),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  iconSize: 32,
                  padding: EdgeInsets.zero,
                  onPressed: state.isLoading
                      ? null
                      : () {
                          PlayerService.getInstance().rewind();
                        },
                  icon: const Icon(Symbols.replay_10),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          if (state.isPlaying == _controller.status.isForwardOrCompleted) {
            state.isPlaying ? _controller.reverse() : _controller.forward();
          }

          // a livestream can be paused while it connects or waits
          final button = IconButton(
            iconSize: 36,
            padding: EdgeInsets.zero,
            onPressed: state.isLoading && state.currentRecord is! Livestream
                ? null
                : () {
                    if (state.isPlaying) {
                      PlayerService.getInstance().pause();
                    } else {
                      PlayerService.getInstance().resume();
                    }
                  },
            icon: AnimatedIcon(
              icon: AnimatedIcons.pause_play,
              progress: _controller,
              size: 36,
            ),
          );
          return rings && state.currentRecord is Livestream
              ? LiveLevelRings(frame: _levels.frame, child: button)
              : button;
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  iconSize: 32,
                  padding: EdgeInsets.zero,
                  onPressed: state.isLoading
                      ? null
                      : () {
                          PlayerService.getInstance().fastForward();
                        },
                  icon: const Icon(Symbols.forward_10),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  iconSize: 32,
                  padding: EdgeInsets.zero,
                  onPressed: state.isLoading
                      ? null
                      : () {
                          PlayerService.getInstance().playNext();
                        },
                  icon: const Icon(Symbols.skip_next_rounded),
                );
        },
      ),
      Consumer<PlayerState>(
        builder: (context, state, child) {
          return state.currentRecord is Livestream
              ? Container()
              : IconButton(
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  onPressed: state.shuffle
                      ? null
                      : () {
                          var nextModeIndex =
                              (state.repeat.index + 1) %
                              PlayerRepeatMode.values.length;
                          PlayerService.getInstance().repeat =
                              PlayerRepeatMode.values[nextModeIndex];
                        },
                  icon: Icon(
                    state.repeat == PlayerRepeatMode.all
                        ? Symbols.repeat_on_rounded
                        : (state.repeat == PlayerRepeatMode.one
                              ? Symbols.repeat_one_on_rounded
                              : Symbols.repeat_rounded),
                  ),
                );
        },
      ),
    ];
  }
}

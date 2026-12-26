import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/physics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/views/records/download_flow.dart';
import 'package:mml_app/components/player/cover_accent_theme.dart';
import 'package:mml_app/components/live/live_badge.dart';
import 'package:mml_app/components/live/live_controls.dart';
import 'package:mml_app/components/live/live_media.dart';
import 'package:mml_app/components/player/mini_player_slot.dart';
import 'package:mml_app/components/player/player_controls.dart';
import 'package:mml_app/components/player/player_cover_hero.dart';
import 'package:mml_app/components/player/player_text_hero.dart';
import 'package:mml_app/components/player/player_seek_bar.dart';
import 'package:mml_app/components/player/player_speed_button.dart';
import 'package:mml_app/components/player/record_queue_carousel.dart';
import 'package:mml_app/components/player/transcript_view.dart';
import 'package:mml_app/components/player/waveform_seek_bar.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/local_record.dart';
import 'package:mml_app/models/player_area.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/theme/wkd_breakpoint.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/services/playlist.dart';
import 'package:mml_app/services/share.dart';
import 'package:mml_app/services/share_link.dart';
import 'package:mml_app/services/transcript.dart';
import 'package:provider/provider.dart';
import 'package:mml_app/theme/wkd_size.dart';

/// Full screen player of the current record on a background of the colors of
/// its cover. The area of the cover can show the records played next, the
/// text or similar records instead, chosen with the tabs at the top. A
/// livestream shows its picture or loudness there. The player slides up from
/// the bottom. The button at the top left, back and dragging the player down
/// return to the mini player; the player follows the finger and springs
/// back, if it is not dragged far enough.
class FullPlayer extends StatefulWidget {
  /// Initializes the player.
  const FullPlayer({super.key});

  /// Tag of the title flying between the mini player and the player.
  static const Object titleTag = 'playerTitle';

  /// Tag of the artist flying between the mini player and the player.
  static const Object artistTag = 'playerArtist';

  static Route<void>? _route;

  static int _shown = 0;

  /// Whether the player is shown, also while it slides in or out.
  static bool get isShown => _shown > 0;

  /// Opens the player above everything, if it is not shown yet.
  static void open(BuildContext context) {
    if (_route?.isActive ?? false) {
      return;
    }

    final reduced = MediaQuery.disableAnimationsOf(context);
    _route = PageRouteBuilder<void>(
      // the screen below shows, while the player is dragged down
      opaque: false,
      transitionDuration: reduced ? Duration.zero : WkdMotion.long,
      reverseTransitionDuration: reduced ? Duration.zero : WkdMotion.long,
      pageBuilder: (_, _, _) => const FullPlayer(),
      // only moved and faded, so its pictures are not painted again on every
      // frame
      transitionsBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: WkdMotion.screenEnter,
          // slides away softly, without speeding up to the end
          reverseCurve: WkdMotion.change,
        );
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            // minimized, it sinks only onto the mini player and dissolves
            // into it; ended, it slides away completely
            final minimizing =
                animation.status == AnimationStatus.reverse &&
                PlayerService.getInstance().isOpen.value;
            final begin = minimizing ? _landing(context) : 1.0;
            return FractionalTranslation(
              translation: Offset(0, begin * (1 - curved.value)),
              child: Opacity(
                opacity: minimizing ? (animation.value * 2).clamp(0.0, 1.0) : 1,
                child: child,
              ),
            );
          },
        );
      },
    );
    Navigator.of(context, rootNavigator: true).push(_route!);
  }

  // share of the height down to the top of the mini player
  static double _landing(BuildContext context) {
    final box =
        MiniPlayerSlot.anchor.currentContext?.findRenderObject() as RenderBox?;
    final height = MediaQuery.sizeOf(context).height;
    if (box == null || !box.attached || !box.hasSize || height <= 0) {
      return 1;
    }

    return (box.localToGlobal(Offset.zero).dy / height).clamp(0.0, 1.0);
  }

  @override
  State<FullPlayer> createState() => _FullPlayerState();
}

class _FullPlayerState extends State<FullPlayer>
    with SingleTickerProviderStateMixin {
  /// Velocity of a swipe down, from which it returns to the mini player.
  static const double _swipeVelocity = 300;

  /// Share of the height, from which a released drag returns to the mini
  /// player.
  static const double _closeShare = 0.25;

  /// Spring moving the player back, if it was not dragged far enough
  /// (expressive spatial default of the design system).
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 0.8,
  );

  /// Distance, by which the player is dragged down.
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );

  PlayerArea _area = PlayerArea.cover;

  String? _favoriteRecordId;
  Future<bool>? _favorite;

  PlayerState? _state;

  // shown, while the player slides away after the playback ended
  Record? _record;

  @override
  void initState() {
    super.initState();
    FullPlayer._shown++;
    PlayerService.getInstance().isOpen.addListener(_closed);
    _state = PlayerService.getInstance().playerState;
  }

  @override
  void dispose() {
    FullPlayer._shown--;
    _drag.dispose();
    PlayerService.getInstance().isOpen.removeListener(_closed);
    super.dispose();
  }

  // the player ends with the playback, also from a full screen video
  void _closed() {
    if (!PlayerService.getInstance().isOpen.value && mounted) {
      final route = ModalRoute.of(context);
      final navigator = Navigator.of(context);
      navigator.popUntil((r) => r == route || r.isFirst);
      if (route?.isCurrent ?? false) {
        navigator.pop();
      }
    }
  }

  void _minimize() => Navigator.of(context).maybePop();

  void _dragUpdate(DragUpdateDetails details) =>
      _drag.value = max(0, _drag.value + details.delta.dy);

  void _dragEnd(DragEndDetails details, double height) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > _swipeVelocity || _drag.value > height * _closeShare) {
      _minimize();
      return;
    }

    _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, velocity));
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (state == null) {
      return const SizedBox.shrink();
    }

    return ChangeNotifierProvider<PlayerState>.value(
      value: state,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          return GestureDetector(
            onVerticalDragUpdate: _dragUpdate,
            onVerticalDragEnd: (details) => _dragEnd(details, height),
            child: AnimatedBuilder(
              animation: _drag,
              // the player shrinks towards the mini player while dragged
              builder: (context, child) {
                final share = height > 0
                    ? (_drag.value / height).clamp(0.0, 1.0)
                    : 0.0;
                return Transform.translate(
                  offset: Offset(0, _drag.value),
                  child: Transform.scale(
                    scale: 1 - share * 0.15,
                    alignment: Alignment.bottomCenter,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        WkdShape.extraLarge * min(1, share * 8),
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: Material(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // the blur is painted once, not again while dragged
                    RepaintBoundary(child: _backdrop(context)),
                    SafeArea(child: Builder(builder: _content)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _backdrop(BuildContext context) => Selector<PlayerState, Record?>(
    selector: (_, state) => state.currentRecord,
    builder: (context, record, _) => _gradient(context, record ?? _record),
  );

  // the colors of the cover from its picture shrunk to a few points and
  // stretched, so they blend softly without a costly blur; from about the
  // waveform down they settle into the surface, so the controls keep their
  // contrast
  Widget _gradient(BuildContext context, Record? record) {
    final colors = Theme.of(context).colorScheme;
    final cover = record is Livestream ? null : record?.getAvatarString();
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: colors.surface),
        // without a cover a glow of the app's colors
        if ((cover == null || cover.isEmpty) && record is! Livestream)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.45),
                radius: 0.9,
                colors: [
                  colors.primaryContainer.withValues(alpha: 0.55),
                  colors.primaryContainer.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        if (cover != null && cover.isNotEmpty)
          Image(
            image: ResizeImage(
              CachedNetworkImageProvider(
                cover,
                cacheKey: cover,
                cacheManager: ImageCacheManager(),
              ),
              width: _backdropPoints,
              height: _backdropPoints,
            ),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            opacity: const AlwaysStoppedAnimation(0.8),
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.45, 0.75],
              colors: [
                colors.surface.withValues(alpha: 0.1),
                colors.surface.withValues(alpha: 0.5),
                colors.surface,
              ],
            ),
          ),
        ),
      ],
    );
  }

  static const int _backdropPoints = 8;

  Widget _content(BuildContext context) {
    final state = context.watch<PlayerState>();
    final record = _record = state.currentRecord ?? _record;
    final areas = _areas(record);
    if (!areas.contains(_area)) {
      _area = PlayerArea.cover;
    }

    final video = record is Livestream && record.hasVideo;
    final theme = Theme.of(context);
    final time = theme.textTheme.labelMedium;
    final info = CoverAccentTheme(
      record: record,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _title(context, record),
          const SizedBox(height: WkdSpace.s2),
          if (record is Livestream) ...[
            // the place of the seek bar stays free, so the title and the button
            // sit where they sit for records
            SizedBox(
              height:
                  WaveformSeekBar.height +
                  MediaQuery.textScalerOf(context)
                      .scale((time?.fontSize ?? 0) * (time?.height ?? 1)),
            ),
            const LiveControls(),
          ] else ...[
            const PlayerSeekBar(),
            const SizedBox(height: WkdSpace.s2),
            const PlayerControls(),
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= WkdBreakpoint.medium &&
            constraints.maxWidth > constraints.maxHeight;
        final media = Padding(
          padding: EdgeInsets.symmetric(
            horizontal: video && !wide ? 0 : WkdSpace.s6,
          ),
          child: _media(context, state, record),
        );
        return Column(
          children: [
            _header(context, state, record),
            if (areas.length > 1)
              CoverAccentTheme(
                record: record,
                child: Builder(
                  builder: (context) => _tabs(context, state, areas),
                ),
              ),
            Expanded(
              child: wide
                  ? Row(
                      children: [
                        Expanded(child: media),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(child: info),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: media),
                        const SizedBox(height: WkdSpace.s8),
                        info,
                        const SizedBox(height: WkdSpace.s6),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  // areas offered for the record; the text only with a text, similar records
  // only if the server offers them
  List<PlayerArea> _areas(Record? record) {
    if (record == null || record is Livestream || record is LocalRecord) {
      return [PlayerArea.cover, if (record is LocalRecord) PlayerArea.upNext];
    }

    return [
      PlayerArea.cover,
      PlayerArea.upNext,
      if (record.hasTranscript) PlayerArea.transcript,
      if (TranscriptService.getInstance().supported.value) PlayerArea.similar,
    ];
  }

  // minimize at the left, ending the playback at the right, the same for
  // records and livestreams
  Widget _header(BuildContext context, PlayerState state, Record? record) {
    final locales = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s1),
      child: Row(
        children: [
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerMinimize,
            onPressed: _minimize,
            icon: const Icon(Symbols.keyboard_arrow_down_rounded),
          ),
          const Spacer(),
          if (record is Livestream) ...[
            LiveBadge(live: record.state.isLive),
            const Spacer(),
          ],
          IconButton(
            iconSize: WkdSpace.s8,
            tooltip: locales.playerStop,
            onPressed: PlayerService.getInstance().closePlayer,
            icon: const Icon(Symbols.close_rounded),
          ),
        ],
      ),
    );
  }

  // sharing and saving belong to the record, so they sit next to its title
  List<Widget> _recordActions(BuildContext context, Record? record) {
    if (record == null || record is LocalRecord || record is Livestream) {
      return const [];
    }

    final locales = AppLocalizations.of(context)!;
    return [
      ValueListenableBuilder<bool>(
        valueListenable: ShareService.getInstance().supported,
        builder: (context, supported, _) => supported
            ? IconButton(
                tooltip: locales.sharePlayLink,
                onPressed: () =>
                    ShareLinkService.getInstance().shareRecord(context),
                icon: const Icon(Symbols.dataset_linked),
              )
            : const SizedBox.shrink(),
      ),
      _favoriteButton(context, record),
    ];
  }

  Widget _favoriteButton(BuildContext context, Record record) {
    if (_favorite == null || _favoriteRecordId != record.recordId) {
      _favoriteRecordId = record.recordId;
      _favorite = PlaylistService.getInstance().isFavorite(record.recordId);
    }

    return FutureBuilder<bool>(
      future: _favorite,
      builder: (context, snapshot) {
        final saved = snapshot.data ?? false;
        return IconButton(
          tooltip: AppLocalizations.of(context)!.playerSave,
          isSelected: saved,
          // a saved record changes its playlists, others are saved
          onPressed: () async {
            if (saved) {
              await DownloadFlow.editPlaylists(record, context);
            } else {
              await DownloadFlow.downloadRecords([record], context);
            }
            if (mounted) {
              setState(() => _favorite = null);
            }
          },
          // the star pops, when the record is saved
          icon: AnimatedSwitcher(
            duration: WkdMotion.of(context, WkdMotion.medium),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: animation.drive(_pop),
                child: child,
              ),
            ),
            child: Icon(
              Symbols.star_rounded,
              key: ValueKey(saved),
              fill: saved ? 1 : 0,
            ),
          ),
        );
      },
    );
  }

  Widget _title(BuildContext context, Record? record) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = record?.title ?? locales.unknown;
    final subtitle = record is Livestream
        ? null
        : record?.artist ?? locales.unknown;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: WkdSpace.s6,
        end: WkdSpace.s4,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tooltip(
                  message: title,
                  triggerMode: TooltipTriggerMode.longPress,
                  child: PlayerTextHero(
                    tag: FullPlayer.titleTag,
                    text: title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (subtitle != null)
                  PlayerTextHero(
                    tag: FullPlayer.artistTag,
                    text: subtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (record != null && record is! Livestream)
            const PlayerSpeedButton(),
          ..._recordActions(context, record),
        ],
      ),
    );
  }

  // tabs below the header; the chosen one shows its area instead of the
  // cover, a second tap shows the cover again
  Widget _tabs(
    BuildContext context,
    PlayerState state,
    List<PlayerArea> areas,
  ) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // tabs in the shape of the chips of the app, the chosen one filled with
    // the color of the cover
    Widget tab(PlayerArea area, IconData icon, String label) {
      final disabled = area == PlayerArea.upNext && state.shuffle;
      final selected = _area == area;
      final color = disabled
          ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
          : selected
          ? theme.colorScheme.onSecondaryContainer
          : theme.colorScheme.onSurfaceVariant;
      final shape = BorderRadius.circular(WkdShape.extraSmall);
      return Flexible(
        child: Tooltip(
          message: disabled ? locales.playerUpNextShuffle : label,
          triggerMode: disabled
              ? TooltipTriggerMode.tap
              : TooltipTriggerMode.longPress,
          child: Semantics(
            button: true,
            selected: selected,
            child: InkWell(
              borderRadius: shape,
              onTap: disabled
                  ? null
                  : () => setState(
                      () => _area = selected ? PlayerArea.cover : area,
                    ),
              child: AnimatedContainer(
                duration: WkdMotion.of(context, WkdMotion.short),
                curve: WkdMotion.change,
                height: WkdSpace.s8,
                padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s3),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.secondaryContainer.withValues(
                          alpha: 0,
                        ),
                  borderRadius: shape,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: WkdSpace.s2,
                  children: [
                    Icon(
                      icon,
                      size: WkdSize.iconSmall,
                      color: color,
                      fill: selected ? 1 : 0,
                    ),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s4,
        0,
        WkdSpace.s4,
        WkdSpace.s2,
      ),
      // as wide as their labels, centered, not stretched over the width
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: WkdSpace.s2,
        children: [
          if (areas.contains(PlayerArea.upNext))
            tab(
              PlayerArea.upNext,
              Symbols.queue_music_rounded,
              locales.playerUpNext,
            ),
          if (areas.contains(PlayerArea.transcript))
            tab(
              PlayerArea.transcript,
              Symbols.lyrics_rounded,
              locales.playerTranscript,
            ),
          if (areas.contains(PlayerArea.similar))
            tab(
              PlayerArea.similar,
              Symbols.library_music_rounded,
              locales.playerSimilar,
            ),
        ],
      ),
    );
  }

  Widget _media(BuildContext context, PlayerState state, Record? record) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    if (record is Livestream) {
      return LiveMedia(livestream: record);
    }

    final area = switch (_area) {
      PlayerArea.upNext => RecordQueueCarousel(
        key: const ValueKey(PlayerArea.upNext),
        reloadKey: (record?.recordId, state.repeat),
        load: () => PlayerService.getInstance().upcoming(count: _upcoming),
        empty: locales.playerNoUpcoming,
        onTap: _play,
      ),
      PlayerArea.similar => RecordQueueCarousel(
        key: const ValueKey(PlayerArea.similar),
        reloadKey: record?.recordId,
        load: () => TranscriptService.getInstance().similar(record!.recordId!),
        empty: locales.noSimilarRecords,
        onTap: (similar) =>
            PlayerService.getInstance().play(similar, null, null),
      ),
      PlayerArea.transcript => DecoratedBox(
        key: const ValueKey(PlayerArea.transcript),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(WkdShape.large),
        ),
        child: TranscriptView(
          record: record!,
          showTitle: false,
          padding: const EdgeInsets.all(WkdSpace.s4),
        ),
      ),
      PlayerArea.cover => _cover(context, record),
    };
    // the areas fade through each other and the new one grows slightly
    return AnimatedSwitcher(
      duration: WkdMotion.of(context, WkdMotion.medium),
      switchInCurve: const Interval(0.3, 1, curve: WkdMotion.enter),
      switchOutCurve: const Interval(0.6, 1, curve: WkdMotion.exit),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: area,
    );
  }

  /// Number of records shown as played next.
  static const int _upcoming = 20;

  // the star grows beyond its size and settles, when it changes
  static final Animatable<double> _pop = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.6,
        end: 1.25,
      ).chain(CurveTween(curve: WkdMotion.enter)),
      weight: 60,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.25,
        end: 1.0,
      ).chain(CurveTween(curve: WkdMotion.change)),
      weight: 40,
    ),
  ]);

  // the records played next continue in the same list
  void _play(Record next) => PlayerService.getInstance().playUpcoming(next);

  // the cover, a little smaller than the area, so the player breathes
  Widget _cover(BuildContext context, Record? record) => CoverAccentTheme(
    key: const ValueKey(PlayerArea.cover),
    record: record,
    child: Builder(builder: (context) => _glowingCover(context, record)),
  );

  // every cover glows softly in its own color, a placeholder in the app's
  Widget _glowingCover(BuildContext context, Record? record) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.88,
        heightFactor: 0.88,
        child: Center(
          child: AspectRatio(
            aspectRatio: 1,
            child: AnimatedContainer(
              duration: WkdMotion.of(context, WkdMotion.medium),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(WkdShape.extraLarge),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.3),
                    blurRadius: WkdSpace.s16,
                  ),
                ],
              ),
              child: PlayerCoverHero(
                record: record,
                radius: WkdShape.extraLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

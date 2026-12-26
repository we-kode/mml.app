import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/cover_accent_theme.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/components/live/live_loudness.dart';
import 'package:mml_app/components/live/live_video.dart';
import 'package:mml_app/components/player/player_cover_hero.dart';
import 'package:mml_app/components/player/player_play_button.dart';
import 'package:mml_app/components/player/player_progress_hero.dart';
import 'package:mml_app/components/player/player_progress_line.dart';
import 'package:mml_app/components/player/player_text_hero.dart';
import 'package:mml_app/services/player/live/live_levels.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:provider/provider.dart';

/// Floating pill of the player above the navigation with the cover, title,
/// play and next of the [state]. A tap or a swipe up opens the [FullPlayer],
/// a swipe down stops the playback. While the playback is paused, next
/// becomes a button ending it and the pill can be swiped away to the side.
/// The line at its upper edge shows the progress and seeks, when dragged.
/// After the playback ended, the pill keeps showing the last record, while
/// it slides away.
class MiniPlayer extends StatefulWidget {
  /// State of the player shown.
  final PlayerState state;

  /// Initializes the pill.
  const MiniPlayer({super.key, required this.state});

  /// Height of the pill (4rem), more with a large font.
  static const double height = WkdSpace.s16;

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  static const double _swipeVelocity = 300;

  static const double _pulseOpacity = 0.35;

  static const double _gripAbove = WkdSpace.s3;

  Record? _record;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<PlayerState>.value(
        value: widget.state,
        child: Builder(builder: _pill),
      );

  Widget _pill(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = context.watch<PlayerState>();
    final record = _record = state.currentRecord ?? _record;
    final live = record is Livestream;
    final paused = !state.isPlaying && !state.isLoading;
    final title = record?.title ?? locales.unknown;
    final subtitle = live
        ? locales.livestreamLive
        : record?.artist ?? locales.unknown;
    // a little lighter than the navigation below, shadowed only in the
    // light theme
    final pill = Material(
      color: colors.surfaceContainerHigh,
      elevation: theme.brightness == Brightness.light ? 3 : 0,
      shadowColor: colors.shadow,
      surfaceTintColor: Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: locales.playerOpen,
        child: InkWell(
          onTap: () => FullPlayer.open(context),
          child: GestureDetector(
            onVerticalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -_swipeVelocity) {
                FullPlayer.open(context);
              } else if (velocity > _swipeVelocity) {
                PlayerService.getInstance().closePlayer();
              }
            },
            // grows with a large font
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: MiniPlayer.height),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s2),
                child: Row(
                  children: [
                    _leading(context, state, record),
                    const SizedBox(width: WkdSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerTextHero(
                            tag: FullPlayer.titleTag,
                            text: title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          live
                              ? Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                )
                              : PlayerTextHero(
                                  tag: FullPlayer.artistTag,
                                  text: subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                        ],
                      ),
                    ),
                    PlayerPlayButton(color: colors.onSurface),
                    AnimatedSwitcher(
                      duration: WkdMotion.of(context, WkdMotion.short),
                      transitionBuilder: WkdMotion.fade,
                      child: paused
                          ? IconButton(
                              key: const ValueKey('stop'),
                              tooltip: locales.playerStop,
                              onPressed:
                                  PlayerService.getInstance().closePlayer,
                              icon: const Icon(Symbols.close_rounded),
                            )
                          : live
                          ? const SizedBox.shrink()
                          : IconButton(
                              key: const ValueKey('next'),
                              tooltip: locales.playerNext,
                              onPressed: state.isLoading
                                  ? null
                                  : PlayerService.getInstance().playNext,
                              icon: const Icon(
                                Symbols.skip_next_rounded,
                                fill: 1,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        WkdSpace.s2,
        0,
        WkdSpace.s2,
        WkdSpace.s2,
      ),
      // only a paused playback can be swiped away, so a playing one is not
      // ended by mistake
      child: Dismissible(
        key: const ValueKey(MiniPlayer),
        direction: paused ? DismissDirection.horizontal : DismissDirection.none,
        // the place closes with the pill sinking away, not after an empty
        // pause
        resizeDuration: null,
        confirmDismiss: (_) async {
          await PlayerService.getInstance().closePlayer();
          return true;
        },
        // the grip of the progress reaches above the pill, so it is easy to
        // hit
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: _gripAbove),
              child: pill,
            ),
            if (!live)
              Positioned(
                left: WkdSpace.s8,
                right: WkdSpace.s8,
                top: 0,
                height: _gripAbove + WkdSpace.s4,
                child: _progress(context, state, record),
              ),
          ],
        ),
      ),
    );
  }

  // line of the progress at the upper edge, which seeks when tapped or
  // dragged within a grip higher than the line
  Widget _progress(BuildContext context, PlayerState state, Record? record) {
    final duration = record?.duration ?? 0;
    final player = PlayerService.getInstance();
    return LayoutBuilder(
      builder: (context, constraints) {
        double at(Offset local) =>
            (local.dx / constraints.maxWidth).clamp(0.0, 1.0) * duration;
        var target = 0.0;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: duration > 0
              ? (details) {
                  player.startSeekDrag();
                  target = at(details.localPosition);
                  player.seek(target);
                }
              : null,
          onHorizontalDragUpdate: duration > 0
              ? (details) {
                  target = at(details.localPosition);
                  player.seek(target);
                }
              : null,
          onHorizontalDragEnd: duration > 0
              ? (_) => player.seek(target, updatePlayerSeek: true)
              : null,
          onTapUp: duration > 0
              ? (details) => player.seek(
                  at(details.localPosition),
                  updatePlayerSeek: true,
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.only(top: _gripAbove),
            child: Align(
              alignment: Alignment.topCenter,
              child: ValueListenableBuilder<double>(
                valueListenable: state.position,
                // in the colors of the waveform of the full player
                builder: (context, position, _) => CoverAccentTheme(
                  record: record,
                  child: PlayerProgressHero(
                    child: PlayerProgressLine(
                      progress: duration > 0 ? position / duration : 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // round cover, small running picture of a livestream with video or an icon,
  // for a livestream without video with the rings of its loudness
  Widget _leading(BuildContext context, PlayerState state, Record? record) {
    final colors = Theme.of(context).colorScheme;
    const size = WkdSpace.s12;
    if (record is! Livestream) {
      return SizedBox.square(
        dimension: size,
        child: PlayerCoverHero(record: record, radius: size / 2),
      );
    }

    final icon = Icon(Symbols.sensors, color: colors.onSurfaceVariant);
    if (record.hasVideo) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(WkdShape.large),
        child: Container(
          color: colors.surfaceContainerHighest,
          width: size * 16 / 9,
          height: size,
          child: LiveVideo(video: state.liveVideo, placeholder: icon),
        ),
      );
    }

    // the circle pulses with the loudness like in the admin app
    return LiveLoudness(
      livestream: record,
      builder: (context, frame) => ValueListenableBuilder<LiveLevelFrame>(
        valueListenable: frame,
        builder: (context, frame, child) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.surfaceContainerHighest,
            boxShadow: [
              if (frame.level > 0) ...[
                BoxShadow(
                  color: colors.primary.withValues(alpha: _pulseOpacity),
                  spreadRadius: frame.level * WkdSpace.s1 * 1.5,
                ),
                BoxShadow(
                  color: colors.primary.withValues(alpha: _pulseOpacity / 2),
                  spreadRadius: frame.level * WkdSpace.s1 * 2,
                ),
              ],
            ],
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: icon),
        ),
      ),
    );
  }
}

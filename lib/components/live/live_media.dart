import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/live/live_level_rings.dart';
import 'package:mml_app/components/live/live_loudness.dart';
import 'package:mml_app/components/live/live_video.dart';
import 'package:mml_app/components/live/live_video_player.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/views/livestreams/video_fullscreen.dart';
import 'package:provider/provider.dart';

/// Area of the cover in the full player for a [livestream]: its picture over
/// the full width with the button for the full screen, as soon as a picture
/// is received, or its loudness as rings.
class LiveMedia extends StatelessWidget {
  /// The played livestream.
  final Livestream livestream;

  /// Initializes the area.
  const LiveMedia({super.key, required this.livestream});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();
    return livestream.hasVideo
        ? _video(context, state)
        : Center(
            child: _rings(
              Icon(
                Symbols.sensors,
                size: WkdSpace.s16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
  }

  // picture of the livestream over the full width with the button for the
  // full screen
  Widget _video(BuildContext context, PlayerState state) {
    final locales = AppLocalizations.of(context)!;
    return Center(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LiveVideo(video: state.liveVideo, placeholder: _placeholder()),
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.all(WkdSpace.s2),
                child: ValueListenableBuilder<Widget?>(
                  valueListenable: state.liveVideo,
                  builder: (context, video, _) => AnimatedSwitcher(
                    duration: WkdMotion.of(context, WkdMotion.short),
                    transitionBuilder: WkdMotion.fade,
                    child: video == null
                        ? const SizedBox.shrink()
                        : IconButton.filledTonal(
                            tooltip: locales.livestreamFullscreen,
                            onPressed: () => _fullscreen(context, state),
                            icon: const Icon(Symbols.fullscreen),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fullscreen(BuildContext context, PlayerState state) {
    final navigator = Navigator.of(context);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => VideoFullscreen(
          child: ListenableBuilder(
            listenable: state,
            builder: (context, _) => LiveVideoPlayer(
              video: state.liveVideo,
              placeholder: _placeholder(),
              title: state.currentRecord?.title ?? '',
              playing: state.isPlaying,
              fullscreen: true,
              onPlayPause: () => state.isPlaying
                  ? PlayerService.getInstance().pause()
                  : PlayerService.getInstance().resume(),
              onClose: PlayerService.getInstance().closePlayer,
              onFullscreen: navigator.pop,
            ),
          ),
        ),
      ),
    );
  }

  Widget _rings(Widget child) => LiveLoudness(
    livestream: livestream,
    builder: (context, frame) => LiveLevelRings(frame: frame, child: child),
  );

  // shown without picture: the loudness
  Widget _placeholder() => Center(
    child: _rings(
      const Icon(Symbols.videocam, size: WkdSpace.s8 + WkdSpace.s1),
    ),
  );
}

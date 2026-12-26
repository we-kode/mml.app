import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/live/live_video.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Shows the picture of a livestream with the title and the controls as
/// overlay. While a picture plays, the overlay hides after [hideAfter] and a
/// touch shows it again.
class LiveVideoPlayer extends StatefulWidget {
  /// Time after which the overlay hides, while a picture plays.
  static const Duration hideAfter = Duration(seconds: 3);

  /// Picture of the livestream.
  final ValueListenable<Widget?> video;

  /// Widget shown, while no picture is received.
  final Widget placeholder;

  /// Title of the livestream.
  final String title;

  /// Whether the livestream plays or the listener wants to listen.
  final bool playing;

  /// Whether the player is shown in full screen.
  final bool fullscreen;

  /// Pauses or resumes the playback.
  final VoidCallback onPlayPause;

  /// Closes the player.
  final VoidCallback onClose;

  /// Opens or leaves the full screen.
  final VoidCallback onFullscreen;

  /// Initializes the player.
  const LiveVideoPlayer({
    super.key,
    required this.video,
    required this.placeholder,
    required this.title,
    required this.playing,
    required this.fullscreen,
    required this.onPlayPause,
    required this.onClose,
    required this.onFullscreen,
  });

  @override
  State<LiveVideoPlayer> createState() => _LiveVideoPlayerState();
}

class _LiveVideoPlayerState extends State<LiveVideoPlayer> {
  bool _shown = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.video.addListener(_show);
    _show();
  }

  @override
  void didUpdateWidget(LiveVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video != widget.video) {
      oldWidget.video.removeListener(_show);
      widget.video.addListener(_show);
    }
    if (oldWidget.playing != widget.playing) {
      _show();
    }
  }

  @override
  void dispose() {
    widget.video.removeListener(_show);
    _timer?.cancel();
    super.dispose();
  }

  // shows the overlay and hides it later, while a picture plays
  void _show() {
    _timer?.cancel();
    if (!_shown && mounted) {
      setState(() => _shown = true);
    }
    if (widget.playing && widget.video.value != null) {
      _timer = Timer(LiveVideoPlayer.hideAfter, () {
        if (mounted) {
          setState(() => _shown = false);
        }
      });
    }
  }

  void _tapped() {
    if (_shown && _timer != null) {
      _timer!.cancel();
      _timer = null;
      setState(() => _shown = false);
    } else {
      _show();
    }
  }

  // runs an action of the overlay and keeps it shown for a while
  VoidCallback _act(VoidCallback action) => () {
    action();
    _show();
  };

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    // the overlay lets the picture shine through a little
    final background = scheme.secondaryContainer.withValues(alpha: 0.72);
    final style = IconButton.styleFrom(backgroundColor: background);
    // a camera cutout on one side insets both sides, so the buttons keep off
    // the rounded corners of the display in full screen
    final insets = MediaQuery.paddingOf(context);
    final side =
        max(insets.left, insets.right) + (widget.fullscreen ? 12.0 : 4.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tapped,
      child: Stack(
        fit: StackFit.expand,
        children: [
          LiveVideo(video: widget.video, placeholder: widget.placeholder),
          IgnorePointer(
            ignoring: !_shown,
            child: AnimatedOpacity(
              opacity: _shown ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  insets.top + 4,
                  side,
                  insets.bottom + 4,
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: WkdSpace.s1,
                          right: WkdSpace.s12 + WkdSpace.s2,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(WkdShape.small),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: scheme.onSecondaryContainer,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton.filledTonal(
                        style: style,
                        tooltip: locales.close,
                        onPressed: widget.onClose,
                        icon: const Icon(Symbols.close),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: IconButton.filledTonal(
                        style: style,
                        iconSize: WkdSpace.s8 + WkdSpace.s1,
                        tooltip: widget.playing
                            ? locales.livestreamPause
                            : locales.livestreamPlay,
                        onPressed: _act(widget.onPlayPause),
                        icon: Icon(
                          widget.playing ? Symbols.pause : Symbols.play_arrow,
                          fill: 1,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: IconButton.filledTonal(
                        style: style,
                        tooltip: widget.fullscreen
                            ? locales.livestreamFullscreenExit
                            : locales.livestreamFullscreen,
                        onPressed: widget.onFullscreen,
                        icon: Icon(
                          widget.fullscreen
                              ? Symbols.fullscreen_exit
                              : Symbols.fullscreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

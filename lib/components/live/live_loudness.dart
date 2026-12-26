import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/services/player/live/live_levels.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';

/// Receives the loudness of the played [livestream] and builds its view with
/// [builder]. The loudness is only received, while this is shown, the app is
/// in the foreground and the livestream plays live.
class LiveLoudness extends StatefulWidget {
  /// The played livestream.
  final Livestream livestream;

  /// Builds the view of the loudness.
  final Widget Function(
    BuildContext context,
    ValueListenable<LiveLevelFrame> frame,
  )
  builder;

  /// Initializes the loudness.
  const LiveLoudness({
    super.key,
    required this.livestream,
    required this.builder,
  });

  @override
  State<LiveLoudness> createState() => _LiveLoudnessState();
}

class _LiveLoudnessState extends State<LiveLoudness>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final LiveLevels _levels = LiveLevels(
    this,
    () => PlayerService.getInstance().playerState?.liveDelay ?? Duration.zero,
  );

  PlayerState? _state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state = PlayerService.getInstance().playerState;
    _state?.addListener(_listen);
    _listen();
  }

  @override
  void didUpdateWidget(LiveLoudness oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  @override
  void dispose() {
    _state?.removeListener(_listen);
    WidgetsBinding.instance.removeObserver(this);
    _levels.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _listen();

  void _listen() {
    final state = _state;
    final foreground =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    _levels.listen(
      foreground && state != null && state.isLive && state.isPlaying
          ? widget.livestream.recordId
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _levels.frame);
}

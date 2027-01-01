import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/components/player/mini_player.dart';
import 'package:mml_app/view_models/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/theme/wkd_motion.dart';

/// Place of the [MiniPlayer] above the navigation. The pill rises out of the
/// navigation, when the player opens, and sinks into it, when the playback
/// ends, while its place closes. Ended from the full player, which covers
/// the pill, it disappears at once. It also opens the [FullPlayer], when the
/// user starts a record.
class MiniPlayerSlot extends StatefulWidget {
  /// Initializes the place.
  const MiniPlayerSlot({super.key});

  /// Key of the pill, at whose place the full player lands, when minimized.
  static final GlobalKey anchor = GlobalKey();

  @override
  State<MiniPlayerSlot> createState() => _MiniPlayerSlotState();
}

class _MiniPlayerSlotState extends State<MiniPlayerSlot>
    with SingleTickerProviderStateMixin {
  final PlayerViewModel _vm = PlayerViewModel();

  late final ValueListenable<bool> _open = _vm.open;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: WkdMotion.medium,
    reverseDuration: WkdMotion.short,
    value: _open.value ? 1 : 0,
  );

  late final Animation<double> _size = CurvedAnimation(
    parent: _controller,
    curve: WkdMotion.enter,
    reverseCurve: WkdMotion.exit,
  );

  PlayerState? _state;

  late final StreamSubscription<void> _requests;

  @override
  void initState() {
    super.initState();
    _state = _vm.state;
    _open.addListener(_changed);
    _requests = _vm.fullPlayerRequests.listen((_) => _openFullPlayer());
  }

  @override
  void dispose() {
    _requests.cancel();
    _open.removeListener(_changed);
    _controller.dispose();
    super.dispose();
  }

  void _openFullPlayer() {
    if (mounted) {
      FullPlayer.open(context);
    }
  }

  void _changed() {
    if (_open.value) {
      setState(() => _state = _vm.state);
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    } else if (FullPlayer.isShown || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0;
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => _controller.isDismissed || state == null
          ? const SizedBox.shrink()
          : SizeTransition(
              sizeFactor: _size,
              alignment: Alignment.topCenter,
              child: FadeTransition(opacity: _size, child: child),
            ),
      child: state == null
          ? null
          : KeyedSubtree(
              key: MiniPlayerSlot.anchor,
              child: MiniPlayer(key: ObjectKey(state), state: state),
            ),
    );
  }
}

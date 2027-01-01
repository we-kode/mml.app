import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the picture of a livestream or the [placeholder], while no picture is
/// received. The screen stays on, while a picture is shown.
class LiveVideo extends StatefulWidget {
  /// Picture of the livestream.
  final ValueListenable<Widget?> video;

  /// Widget shown, while no picture is received.
  final Widget placeholder;

  /// Initializes the view.
  const LiveVideo({super.key, required this.video, required this.placeholder});

  @override
  State<LiveVideo> createState() => _LiveVideoState();
}

class _LiveVideoState extends State<LiveVideo> {
  static const MethodChannel _platform = MethodChannel('de.wekode.mml');

  // number of views showing a picture, e.g. in the player and full screen
  static int _shown = 0;

  bool _keepsScreenOn = false;

  @override
  void initState() {
    super.initState();
    widget.video.addListener(_changed);
    _changed();
  }

  @override
  void didUpdateWidget(LiveVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video != widget.video) {
      oldWidget.video.removeListener(_changed);
      widget.video.addListener(_changed);
      _changed();
    }
  }

  @override
  void dispose() {
    widget.video.removeListener(_changed);
    _keepScreenOn(false);
    super.dispose();
  }

  void _changed() => _keepScreenOn(widget.video.value != null);

  void _keepScreenOn(bool keep) {
    if (keep == _keepsScreenOn) {
      return;
    }

    _keepsScreenOn = keep;
    final before = _shown > 0;
    _shown += keep ? 1 : -1;
    if (before != _shown > 0) {
      _platform
          .invokeMethod('keepScreenOn', _shown > 0)
          .then((_) {}, onError: (Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Widget?>(
    valueListenable: widget.video,
    builder: (context, video, _) => video == null
        ? widget.placeholder
        : ColoredBox(color: Theme.of(context).colorScheme.scrim, child: video),
  );
}

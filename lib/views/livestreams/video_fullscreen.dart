import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the player of a livestream with video in full screen and landscape.
/// The orientation and the system bars are given back, when it is left.
class VideoFullscreen extends StatefulWidget {
  /// Player of the livestream.
  final Widget child;

  /// Initializes the view.
  const VideoFullscreen({super.key, required this.child});

  @override
  State<VideoFullscreen> createState() => _VideoFullscreenState();
}

class _VideoFullscreenState extends State<VideoFullscreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // the app allows all orientations and draws behind the system bars
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    body: widget.child,
  );
}

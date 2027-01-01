import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mml_app/services/player/live/live_backend.dart';
import 'package:mml_app/services/player/live/live_exception.dart';
import 'package:mml_app/types/livestreams/live_failure.dart';
import 'package:video_player/video_player.dart';

/// Plays a livestream with video with low latency HLS, if WebRTC does not
/// reach the server. The delay is 1 to 3 seconds.
class VideoHlsLiveBackend implements LiveBackend {
  final StreamController<void> _lost = StreamController.broadcast();
  final ValueNotifier<Widget?> _video = ValueNotifier(null);
  VideoPlayerController? _controller;

  @override
  Stream<void> get lost => _lost.stream;

  @override
  ValueListenable<Widget?> get video => _video;

  @override
  Duration get delay {
    final value = _controller?.value;
    if (value == null || value.buffered.isEmpty) {
      return Duration.zero;
    }

    final delay = value.buffered.last.end - value.position;
    return delay.isNegative ? Duration.zero : delay;
  }

  @override
  Future<void> start(Uri url, Map<String, String> headers) async {
    // the playback goes on in the background, until a session with audio
    // only takes over
    final controller = VideoPlayerController.networkUrl(
      url,
      formatHint: VideoFormat.hls,
      httpHeaders: headers,
      videoPlayerOptions: VideoPlayerOptions(
        allowBackgroundPlayback: true,
        preventsDisplaySleepDuringVideoPlayback: false,
      ),
    );
    _controller = controller;
    try {
      await controller.initialize();
    } catch (_) {
      await stop();
      throw const LiveException(LiveFailure.network);
    }

    controller.addListener(() => _changed(controller));
    await controller.play();
  }

  @override
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    _video.value = null;
    // the view of the controller is removed with the next frame
    if (controller != null) {
      unawaited(
        WidgetsBinding.instance.endOfFrame.then((_) => controller.dispose()),
      );
    }
  }

  void _changed(VideoPlayerController controller) {
    if (_controller != controller) {
      return;
    }

    final value = controller.value;
    if (value.hasError || value.isCompleted) {
      _lost.add(null);
    } else if (_video.value == null &&
        value.size.width > 0 &&
        value.position > Duration.zero) {
      _video.value = Center(
        child: AspectRatio(
          aspectRatio: value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      );
    }
  }
}

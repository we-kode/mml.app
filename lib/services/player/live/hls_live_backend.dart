import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mml_app/services/player/live/live_backend.dart';
import 'package:mml_app/services/player/live/live_exception.dart';
import 'package:mml_app/types/livestreams/live_failure.dart';

/// Plays the audio of a livestream with low latency HLS, if WebRTC does not reach the
/// server. The delay is 1 to 3 seconds.
class HlsLiveBackend implements LiveBackend {
  final StreamController<void> _lost = StreamController.broadcast();
  AudioPlayer? _player;
  StreamSubscription? _subscription;

  @override
  Stream<void> get lost => _lost.stream;

  @override
  final ValueListenable<Widget?> video = ValueNotifier(null);

  @override
  Duration get delay {
    final player = _player;
    if (player == null) {
      return Duration.zero;
    }

    final delay = player.bufferedPosition - player.position;
    return delay.isNegative ? Duration.zero : delay;
  }

  @override
  Future<void> start(Uri url, Map<String, String> headers) async {
    // Outside release builds the proxy streams through MMLHttpOverrides, which
    // accepts self-signed certificates of development servers.
    final player = AudioPlayer(useProxyForRequestHeaders: !kReleaseMode);
    _player = player;
    try {
      await player.setUrl(url.toString(), headers: headers);
    } on PlayerException catch (e) {
      await stop();
      throw LiveException(
        e.code == 401 || e.code == 403
            ? LiveFailure.unauthorized
            : e.code == 404
            ? LiveFailure.offline
            : LiveFailure.network,
      );
    } catch (_) {
      await stop();
      throw const LiveException(LiveFailure.network);
    }

    _subscription = player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _lost.add(null);
      }
    }, onError: (Object _) => _lost.add(null));
    unawaited(player.play());
  }

  @override
  Future<void> stop() async {
    final player = _player;
    _player = null;
    await _subscription?.cancel();
    _subscription = null;
    await player?.stop();
    await player?.dispose();
  }
}

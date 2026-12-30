import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mml_app/services/player/live/live_backend.dart';
import 'package:mml_app/services/player/live/live_exception.dart';
import 'package:mml_app/types/livestreams/live_failure.dart';

/// Plays a livestream in real time with WebRTC. The session is opened with
/// WHEP and receives audio and, if wanted, video. The jitter buffer is
/// limited, so the delay stays low in busy networks.
class WebRtcLiveBackend implements LiveBackend {
  /// Largest number of audio packets in the jitter buffer, 10 ms each.
  static const int jitterBufferMaxPackets = 30;

  /// Time to establish the connection, after which another way is tried.
  static const Duration connectTimeout = Duration(seconds: 8);

  /// Longest wait for the gathering of the own addresses.
  static const Duration gatheringTimeout = Duration(seconds: 2);

  static bool _audioConfigured = false;

  final Dio _dio;
  final bool _receivesVideo;
  final StreamController<void> _lost = StreamController.broadcast();
  final ValueNotifier<Widget?> _video = ValueNotifier(null);
  RTCPeerConnection? _connection;
  RTCVideoRenderer? _renderer;
  Uri? _session;
  Map<String, String> _headers = {};

  /// Creates the backend, which sends WHEP requests with [dio] and also
  /// receives the video, if [video] is true.
  WebRtcLiveBackend({Dio? dio, bool video = false})
    : _dio = dio ?? Dio(),
      _receivesVideo = video;

  @override
  Stream<void> get lost => _lost.stream;

  @override
  Duration get delay => Duration.zero;

  @override
  ValueListenable<Widget?> get video => _video;

  @override
  Future<void> start(Uri url, Map<String, String> headers) async {
    await _configureAudio();
    _headers = headers;
    final connection = await createPeerConnection({
      'sdpSemantics': 'unified-plan',
      'iceServers': [],
      'audioJitterBufferMaxPackets': jitterBufferMaxPackets,
      'audioJitterBufferFastAccelerate': true,
    });
    _connection = connection;
    final connected = Completer<void>();
    unawaited(connected.future.then((_) {}, onError: (_) {}));
    connection.onConnectionState = (state) {
      switch (state) {
        case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
          if (!connected.isCompleted) {
            connected.complete();
          }
        case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
        case RTCPeerConnectionState.RTCPeerConnectionStateClosed:
          if (!connected.isCompleted) {
            connected.completeError(const LiveException(LiveFailure.network));
          } else if (_connection == connection) {
            _lost.add(null);
          }
        default:
      }
    };

    try {
      await connection.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
      );
      if (_receivesVideo) {
        connection.onTrack = _show;
        await connection.addTransceiver(
          kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
          init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
        );
      }
      await connection.setLocalDescription(await connection.createOffer());
      await _gathered(connection);
      final offer = await connection.getLocalDescription();
      final answer = await _post(url, offer!.sdp!);
      await connection.setRemoteDescription(
        RTCSessionDescription(answer, 'answer'),
      );
      await connected.future.timeout(
        connectTimeout,
        onTimeout: () => throw const LiveException(LiveFailure.network),
      );
    } catch (e) {
      await stop();
      if (e is LiveException) {
        rethrow;
      }
      throw const LiveException(LiveFailure.network);
    }
  }

  @override
  Future<void> stop() async {
    final connection = _connection;
    final session = _session;
    final renderer = _renderer;
    _connection = null;
    _session = null;
    _renderer = null;
    _video.value = null;
    await connection?.close();
    if (renderer != null) {
      // the view of the renderer is removed with the next frame
      unawaited(
        SchedulerBinding.instance.endOfFrame.then((_) => renderer.dispose()),
      );
    }
    if (session != null) {
      unawaited(
        _dio
            .deleteUri(session, options: Options(headers: _headers))
            .then((_) {}, onError: (_) {}),
      );
    }
  }

  Future<void> _show(RTCTrackEvent event) async {
    if (event.track.kind != 'video' || _renderer != null) {
      return;
    }

    final renderer = RTCVideoRenderer();
    _renderer = renderer;
    await renderer.initialize();
    final stream = event.streams.isNotEmpty
        ? event.streams.first
        : (await createLocalMediaStream('video')
            ..addTrack(event.track));
    // a stopped backend already disposes the renderer
    if (_renderer != renderer) {
      return;
    }

    renderer.onFirstFrameRendered = () {
      if (_renderer == renderer) {
        _video.value = RTCVideoView(renderer);
      }
    };
    renderer.srcObject = stream;
  }

  Future<void> _gathered(RTCPeerConnection connection) async {
    if (connection.iceGatheringState ==
        RTCIceGatheringState.RTCIceGatheringStateComplete) {
      return;
    }

    final complete = Completer<void>();
    connection.onIceGatheringState = (state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !complete.isCompleted) {
        complete.complete();
      }
    };
    await complete.future.timeout(gatheringTimeout, onTimeout: () {});
  }

  Future<String> _post(Uri url, String offer) async {
    final Response<String> response;
    try {
      response = await _dio.postUri<String>(
        url,
        data: offer,
        options: Options(
          headers: {
            ..._headers,
            HttpHeaders.contentTypeHeader: 'application/sdp',
          },
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
    } on DioException {
      throw const LiveException(LiveFailure.network);
    }

    switch (response.statusCode) {
      case 201:
        final location = response.headers.value(HttpHeaders.locationHeader);
        _session = location == null ? null : url.resolve(location);
        return response.data ?? '';
      case 401:
      case 403:
        throw const LiveException(LiveFailure.unauthorized);
      case 400:
      case 404:
        throw const LiveException(LiveFailure.offline);
      default:
        throw const LiveException(LiveFailure.network);
    }
  }

  static Future<void> _configureAudio() async {
    if (_audioConfigured) {
      return;
    }

    _audioConfigured = true;
    if (Platform.isAndroid) {
      // the audio attributes of the playback are fixed, when WebRTC is
      // initialized, so it plays as media instead of as call
      await WebRTC.initialize(
        options: {
          'androidAudioConfiguration': AndroidAudioConfiguration.media.toMap(),
        },
      );
      await Helper.setAndroidAudioConfiguration(
        AndroidAudioConfiguration.media,
      );
    } else if (Platform.isIOS) {
      // WebRTC plays as call by default; its default option allowBluetooth is
      // only allowed for calls, so without own options iOS refuses playback
      await Helper.setAppleAudioConfiguration(
        AppleAudioConfiguration(
          appleAudioCategory: AppleAudioCategory.playback,
          appleAudioCategoryOptions: const {},
          appleAudioMode: AppleAudioMode.default_,
        ),
      );
    }
  }
}

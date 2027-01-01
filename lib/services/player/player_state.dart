import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';

/// State of the player used to display changes on the [PlayerSheet].
class PlayerState extends ChangeNotifier {
  /// [MMLAudioHandler] that handles the play state.
  final MMLAudioHandler _audioHandler;

  /// Current seek position, for widgets that only depend on the position and
  /// are therefore rebuilt separately.
  final ValueNotifier<double> position = ValueNotifier(0);

  /// Initializes the player state.
  PlayerState(this._audioHandler);

  /// The current played record.
  Record? get currentRecord => _audioHandler.currentRecord;

  /// The current sekk position of the played record.
  double get currentSeekPosition => _audioHandler.currentSeekPosition;

  /// Bool, that indicates, whether the record is playing or not.
  bool get isPlaying => _audioHandler.isPlaying;

  /// Repeat mode that is currently set.
  PlayerRepeatMode get repeat => _audioHandler.repeat;

  /// Bool, that indicates, whether shuffle is enabled or not.
  bool get shuffle => _audioHandler.shuffle;

  /// Indicates, that the source to be played is loading.
  bool get isLoading => _audioHandler.isLoading;

  /// Whether a livestream waits until it sends again.
  bool get isWaiting => _audioHandler.isWaiting;

  /// Whether the current livestream can not be received in this network,
  /// because the device supports no other way.
  bool get isUnreachable => _audioHandler.isUnreachable;

  /// Whether the current livestream is played in real time and sends its
  /// loudness.
  bool get isLive => _audioHandler.isLive;

  /// Time, by which a livestream is played behind the received audio.
  Duration get liveDelay => _audioHandler.liveDelay;

  /// Shows the picture of the current livestream or null, while no picture is
  /// received.
  ValueListenable<Widget?> get liveVideo => _audioHandler.liveVideo;

  /// The current speed of the playback.
  double get speed => _audioHandler.speed;

  /// Notifies for changes the listeners.
  ///
  /// Should be used if the state changes.
  void update() {
    updatePosition();
    notifyListeners();
  }

  /// Notifies the listeners of [position].
  ///
  /// Should be used if only the position changes.
  void updatePosition() {
    position.value = currentSeekPosition;
  }
}

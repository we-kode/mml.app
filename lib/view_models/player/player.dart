import 'package:flutter/foundation.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/services/records/waveform.dart';

/// View model of the player. It keeps no state of its own, so widgets create
/// it, whenever they are built.
class PlayerViewModel {
  final PlayerService _player = PlayerService.getInstance();
  final WaveformService _waveforms = WaveformService.getInstance();

  /// Whether the player is shown, notifies about changes.
  ValueListenable<bool> get open => _player.isOpen;

  /// Whether the player is shown.
  bool get isOpen => _player.isOpen.value;

  /// Notifies, when the full player should be shown, because the user started
  /// a record.
  Stream<void> get fullPlayerRequests => _player.fullPlayerRequests;

  /// State of the player or null, until a record is played.
  PlayerState? get state => _player.playerState;

  /// Time, by which a livestream is played behind the received audio.
  Duration get liveDelay => state?.liveDelay ?? Duration.zero;

  /// Played share of the current record between 0 and 1.
  double get progress {
    final duration = state?.currentRecord?.duration ?? 0;
    return duration > 0
        ? ((state?.position.value ?? 0) / duration).clamp(0.0, 1.0)
        : 0;
  }

  /// Whether the user chose the plain seek bar instead of the waveform.
  bool get plainSeekBar => _waveforms.plainSeekBar;

  /// Whether a record of the playlist with the [playlistId] is current.
  bool isPlaylistCurrent(int playlistId) {
    final record = state?.currentRecord;
    return isOpen && record is LocalRecord && record.playlist.id == playlistId;
  }

  /// Loads the loudness of the [record] for its waveform.
  Future<List<int>?> peaks(Record record) => _waveforms.peaks(record);

  /// Returns the loudness of the [record], if it is loaded already.
  List<int>? loadedPeaks(Record record) => _waveforms.loaded(record);

  /// Plays the [record] on its own.
  Future<void> play(Record record) => _player.play(record, null, null);

  /// Loads up to [count] records played next.
  Future<List<Record>> upcoming(int count) => _player.upcoming(count: count);

  /// Plays the [record] from the records played next.
  Future<void> playUpcoming(Record record) => _player.playUpcoming(record);

  /// Pauses the playback.
  void pause() => _player.pause();

  /// Resumes the playback.
  void resume() => _player.resume();

  /// Pauses or resumes the playback.
  void togglePlay() => state?.isPlaying ?? false ? pause() : resume();

  /// Stops the playback and closes the player.
  Future<void> close() => _player.closePlayer();

  /// Plays the next record.
  Future<void> playNext() => _player.playNext();

  /// Plays the previous record.
  Future<void> playPrevious() => _player.playPrevious();

  /// Moves the playback back by some seconds.
  Future<void> rewind() => _player.rewind();

  /// Moves the playback forward by some seconds.
  Future<void> fastForward() => _player.fastForward();

  /// Turns shuffle on or off.
  void toggleShuffle() => _player.shuffle = !state!.shuffle;

  /// Chooses the next repeat mode.
  void changeRepeat() => _player.repeat = PlayerRepeatMode
      .values[(state!.repeat.index + 1) % PlayerRepeatMode.values.length];

  /// Raises the speed of the playback.
  void speedUp() => _player.speedUp();

  /// Starts dragging the position.
  void startSeek() => _player.startSeekDrag();

  /// Shows the [position], while it is dragged.
  Future<void> dragSeek(double position) => _player.seek(position);

  /// Continues the playback at the [position].
  Future<void> seek(double position) =>
      _player.seek(position, updatePlayerSeek: true);
}

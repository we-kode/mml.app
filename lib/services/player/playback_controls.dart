import 'package:audio_service/audio_service.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';

/// Controls of the playback in the notification and the media controls of the
/// system.
///
/// The media controls of Android 13+ ignore [MediaControl.stop] and show only
/// the first custom actions, so there a custom close action follows the action
/// shown before it.
class PlaybackControls {
  /// All controls in the order they are shown.
  final List<MediaControl> controls;

  /// Indices of the [controls] shown in the compact notification.
  final List<int> compactIndices;

  const PlaybackControls._(this.controls, this.compactIndices);

  /// Creates the controls of a record. [withoutStop] tells, whether the system
  /// ignores [MediaControl.stop].
  factory PlaybackControls.record({
    required bool playing,
    required bool shuffle,
    required PlayerRepeatMode repeat,
    required bool withoutStop,
    required AppLocalizations locales,
  }) {
    final controls = [
      MediaControl.custom(
        androidIcon: switch (repeat) {
          PlayerRepeatMode.all => 'drawable/repeat_on',
          PlayerRepeatMode.one => 'drawable/repeat_one_on',
          PlayerRepeatMode.none => 'drawable/repeat',
        },
        label: locales.repeat,
        name: MMLMediaConstants.customActionRepeat,
      ),
      MediaControl.custom(
        androidIcon: shuffle ? 'drawable/shuffle_on' : 'drawable/shuffle',
        label: locales.shuffle,
        name: MMLMediaConstants.customActionShuffle,
      ),
      if (!shuffle) MediaControl.skipToPrevious,
      if (playing) MediaControl.pause else MediaControl.play,
      if (!withoutStop) MediaControl.stop,
      MediaControl.skipToNext,
    ];
    if (withoutStop) {
      // during shuffle the system shows the repeat action in the place of the
      // missing previous action, so shuffle comes before close
      controls.insert(shuffle ? 2 : 1, _close(locales));
    }
    return PlaybackControls._(controls, shuffle ? [0, 2] : [0, 1, 3]);
  }

  /// Creates the controls of a livestream. [withoutStop] tells, whether the
  /// system ignores [MediaControl.stop].
  factory PlaybackControls.livestream({
    required bool playing,
    required bool withoutStop,
    required AppLocalizations locales,
  }) => PlaybackControls._(
    [
      if (playing) MediaControl.pause else MediaControl.play,
      if (withoutStop) _close(locales) else MediaControl.stop,
    ],
    const [0, 1],
  );

  static MediaControl _close(AppLocalizations locales) => MediaControl.custom(
    androidIcon: 'drawable/close',
    label: locales.stop,
    name: MMLMediaConstants.customActionStop,
  );
}

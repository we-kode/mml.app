import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/l10n/mml_app_localizations_en.dart';
import 'package:mml_app/services/player/playback_controls.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';

void main() {
  final locales = AppLocalizationsEn();

  // names of the custom controls, actions of the others
  List<Object> names(PlaybackControls controls) => [
    for (final control in controls.controls)
      control.customAction?.name ?? control.action,
  ];

  PlaybackControls record({
    bool playing = true,
    bool shuffle = false,
    PlayerRepeatMode repeat = PlayerRepeatMode.none,
    bool withoutStop = false,
  }) => PlaybackControls.record(
    playing: playing,
    shuffle: shuffle,
    repeat: repeat,
    withoutStop: withoutStop,
    locales: locales,
  );

  const repeat = MMLMediaConstants.customActionRepeat;
  const shuffle = MMLMediaConstants.customActionShuffle;
  const close = MMLMediaConstants.customActionStop;

  test('a record has all controls, without the previous one in shuffle', () {
    final controls = record();
    expect(names(controls), [
      repeat,
      shuffle,
      MediaAction.skipToPrevious,
      MediaAction.pause,
      MediaAction.stop,
      MediaAction.skipToNext,
    ]);
    expect(controls.compactIndices, [0, 1, 3]);

    final shuffled = record(playing: false, shuffle: true);
    expect(names(shuffled), [
      repeat,
      shuffle,
      MediaAction.play,
      MediaAction.stop,
      MediaAction.skipToNext,
    ]);
    expect(shuffled.compactIndices, [0, 2]);
  });

  test(
    'close stays behind the visible actions, if the system ignores stop',
    () {
      expect(names(record(withoutStop: true)), [
        repeat,
        close,
        shuffle,
        MediaAction.skipToPrevious,
        MediaAction.pause,
        MediaAction.skipToNext,
      ]);
      expect(names(record(withoutStop: true, shuffle: true)), [
        repeat,
        shuffle,
        close,
        MediaAction.pause,
        MediaAction.skipToNext,
      ]);
    },
  );

  test('the icons show shuffle and the repeat mode', () {
    List<String> icons(PlaybackControls controls) => [
      for (final control in controls.controls.take(2)) control.androidIcon,
    ];
    expect(icons(record()), ['drawable/repeat', 'drawable/shuffle']);
    expect(icons(record(repeat: PlayerRepeatMode.all, shuffle: true)), [
      'drawable/repeat_on',
      'drawable/shuffle_on',
    ]);
    expect(
      icons(record(repeat: PlayerRepeatMode.one)).first,
      'drawable/repeat_one_on',
    );
  });

  test('a livestream can only be paused and stopped', () {
    PlaybackControls livestream(bool playing, bool withoutStop) =>
        PlaybackControls.livestream(
          playing: playing,
          withoutStop: withoutStop,
          locales: locales,
        );
    expect(names(livestream(true, false)), [
      MediaAction.pause,
      MediaAction.stop,
    ]);
    expect(names(livestream(false, true)), [MediaAction.play, close]);
    expect(livestream(true, false).compactIndices, [0, 1]);
  });
}

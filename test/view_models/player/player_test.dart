import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/view_models/player/player.dart';

class _Handler extends Fake implements MMLAudioHandler {
  @override
  Record? currentRecord = LocalRecord(
    recordId: 'r',
    checksum: 'c',
    playlist: Playlist(id: 7, name: 'List'),
    duration: 200,
  );

  @override
  double currentSeekPosition = 50;

  @override
  bool isPlaying = false;

  @override
  bool shuffle = false;

  @override
  PlayerRepeatMode repeat = PlayerRepeatMode.none;

  @override
  Future<void> play() async => isPlaying = true;
}

void main() {
  final service = PlayerService.getInstance();
  final vm = PlayerViewModel();
  late _Handler handler;

  setUp(() {
    handler = _Handler();
    service.audioHandler = handler;
    service.playerState = PlayerState(handler);
  });

  tearDown(() {
    service.playerState = null;
    service.isOpen.value = false;
  });

  test('describes the played record', () {
    expect((vm.progress, vm.isPlaylistCurrent(7)), (0, false));

    service.isOpen.value = true;
    vm.state!.update();
    expect(vm.progress, 0.25);
    expect(vm.isPlaylistCurrent(7), isTrue);
    expect(vm.isPlaylistCurrent(8), isFalse);

    service.playerState = null;
    expect((vm.progress, vm.isPlaylistCurrent(7)), (0, false));
  });

  test('changes the playback', () {
    vm.togglePlay();
    expect(handler.isPlaying, isTrue);

    for (final mode in [
      ...PlayerRepeatMode.values.skip(PlayerRepeatMode.none.index + 1),
      ...PlayerRepeatMode.values.take(PlayerRepeatMode.none.index + 1),
    ]) {
      vm.changeRepeat();
      expect(handler.repeat, mode);
    }

    vm.changeRepeat();
    vm.toggleShuffle();
    expect((handler.shuffle, handler.repeat), (true, PlayerRepeatMode.none));
  });
}

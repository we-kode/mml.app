import 'package:mml_app/services/player/playback_resume.dart';
import 'package:mml_app/types/common/storage_key.dart';
import 'package:mml_app/view_models/settings/settings_section.dart';

/// View model of the settings of the player.
class PlaybackSettingsViewModel extends SettingsSectionViewModel {
  /// Whether the playback is continued after the app was restarted.
  late bool resumePlayback;

  /// Whether a tapped record starts in the mini player instead of the full
  /// player.
  bool miniPlayerStart = false;

  /// Whether the player shows the plain seek bar instead of the waveform.
  bool plainSeekBar = false;

  @override
  Future<void> load() async {
    resumePlayback = await PlaybackResumeService.getInstance().isEnabled();
    miniPlayerStart = await storage.getFlag(StorageKey.miniPlayerStart);
    plainSeekBar = await storage.getFlag(StorageKey.plainSeekBar);
  }

  /// Sets whether the playback is continued after the app was restarted.
  Future<void> updateResumePlayback(bool value) async {
    resumePlayback = value;
    await PlaybackResumeService.getInstance().setEnabled(value);
    changed();
  }

  /// Sets whether a tapped record starts in the mini player.
  Future<void> updateMiniPlayerStart(bool value) {
    miniPlayerStart = value;
    return saveFlag(StorageKey.miniPlayerStart, value);
  }

  /// Sets whether the player shows the plain seek bar.
  Future<void> updatePlainSeekBar(bool value) {
    plainSeekBar = value;
    return saveFlag(StorageKey.plainSeekBar, value);
  }
}

import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/models/settings/settings_entry.dart';
import 'package:mml_app/view_models/settings/settings.dart';
import 'package:mml_app/views/settings/sections/entry_tiles.dart';

/// Player and resuming of the playback.
List<SettingsEntry> playbackEntries(SettingsViewModel vm) {
  final locales = vm.locales;
  final settings = vm.playback;
  return [
    toggleEntry(
      Symbols.play_circle,
      locales.resumePlayback,
      settings.resumePlayback,
      settings.updateResumePlayback,
      hint: locales.resumePlaybackHint,
    ),
    toggleEntry(
      Symbols.picture_in_picture_alt,
      locales.miniPlayerStart,
      settings.miniPlayerStart,
      settings.updateMiniPlayerStart,
      hint: locales.miniPlayerStartHint,
    ),
    toggleEntry(
      Symbols.linear_scale,
      locales.plainSeekBar,
      settings.plainSeekBar,
      settings.updatePlainSeekBar,
      hint: locales.plainSeekBarHint,
    ),
  ];
}

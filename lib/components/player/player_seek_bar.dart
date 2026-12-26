import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/player_progress_hero.dart';
import 'package:mml_app/components/player/waveform_seek_bar.dart';
import 'package:mml_app/extensions/duration_double.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:mml_app/services/waveform.dart';
import 'package:provider/provider.dart';

/// Seek bar of the current record with the played and the total time below.
/// It shows the
/// waveform of the record, while the server has its peaks and the user did
/// not choose the plain seek bar.
class PlayerSeekBar extends StatefulWidget {
  /// Initializes the seek bar.
  const PlayerSeekBar({super.key});

  @override
  State<PlayerSeekBar> createState() => _PlayerSeekBarState();
}

class _PlayerSeekBarState extends State<PlayerSeekBar> {
  String? _recordId;

  Future<List<int>?>? _peaks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<PlayerState>();
    final record = state.currentRecord;
    final recordId = record?.recordId;
    if (recordId != _recordId) {
      _recordId = recordId;
      _peaks = recordId == null
          ? null
          : WaveformService.getInstance().peaks(record!);
    }

    final duration = state.currentRecord?.duration ?? 0;
    final player = PlayerService.getInstance();
    final time = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // loaded peaks show at once, also in the first frame of the full player
    return FutureBuilder<List<int>?>(
      key: ValueKey(recordId),
      future: _peaks,
      initialData: record == null
          ? null
          : WaveformService.getInstance().loaded(record),
      builder: (context, snapshot) {
        final peaks = snapshot.data;
        // while the peaks load, the place of the waveform stays empty
        // instead of showing the plain seek bar first
        final loading =
            peaks == null &&
            snapshot.connectionState != ConnectionState.done &&
            !WaveformService.getInstance().plainSeekBar;
        return ValueListenableBuilder<double>(
          valueListenable: state.position,
          builder: (context, position, _) {
            final value = position.clamp(0.0, duration);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // the line of the mini player grows into the bar
                if (loading)
                  const SizedBox(height: WaveformSeekBar.height)
                else if (peaks != null)
                  PlayerProgressHero(
                    peaks: peaks,
                    inset: WkdSpace.s6,
                    child: WaveformSeekBar(
                      peaks: peaks,
                      value: value,
                      max: duration,
                      semanticValue: value.asFormattedDuration(),
                      playing:
                          state.isPlaying &&
                          !state.isLoading &&
                          !state.isWaiting,
                      speed: state.speed,
                      onChangeStart: player.startSeekDrag,
                      onChanged: player.seek,
                      onChangeEnd: (value) =>
                          player.seek(value, updatePlayerSeek: true),
                    ),
                  )
                else
                  PlayerProgressHero(
                    inset: WkdSpace.s6,
                    child: Slider(
                      value: value,
                      max: duration,
                      onChangeStart: (_) => player.startSeekDrag(),
                      onChanged: player.seek,
                      onChangeEnd: (value) =>
                          player.seek(value, updatePlayerSeek: true),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: WkdSpace.s6),
                  // with a large font, the total time moves below
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(position.asFormattedDuration(), style: time),
                        Text(duration.asFormattedDuration(), style: time),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

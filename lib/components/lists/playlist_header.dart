import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/cover_mosaic.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/local_record.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Head of a playlist with the covers of its [records], their number and
/// the buttons to play them in order or shuffled. While a record of the
/// playlist plays, the play button pauses it, while it is paused, the button
/// resumes it.
class PlaylistHeader extends StatelessWidget {
  /// Id of the playlist.
  final int playlistId;

  /// Loads the records of the playlist.
  final Future<List<Record>> records;

  /// Plays the playlist from its first record.
  final VoidCallback onPlay;

  /// Plays the playlist shuffled.
  final VoidCallback onShuffle;

  /// Initializes the head.
  const PlaylistHeader({
    super.key,
    required this.playlistId,
    required this.records,
    required this.onPlay,
    required this.onShuffle,
  });

  /// Size of the covers (6rem).
  static const double _coverSize = WkdSpace.s4 * 6;

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return FutureBuilder<List<Record>>(
      future: records,
      builder: (context, snapshot) {
        final records = snapshot.data ?? const [];
        return Row(
          children: [
            SizedBox(
              width: _coverSize,
              child: CoverMosaic(records: records),
            ),
            const SizedBox(width: WkdSpace.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locales.playlistRecordCount(records.length),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: WkdSpace.s2),
                  Wrap(
                    spacing: WkdSpace.s2,
                    runSpacing: WkdSpace.s2,
                    children: [
                      _play(context, records.isEmpty),
                      TextButton.icon(
                        onPressed: records.isEmpty ? null : onShuffle,
                        icon: const Icon(Symbols.shuffle),
                        label: Text(locales.playlistShuffle),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // plays the playlist, or pauses and resumes it, while it is played
  Widget _play(BuildContext context, bool empty) {
    final locales = AppLocalizations.of(context)!;
    final player = PlayerService.getInstance();
    return ValueListenableBuilder<bool>(
      valueListenable: player.isOpen,
      builder: (context, open, _) => ListenableBuilder(
        listenable: player.playerState ?? const AlwaysStoppedAnimation(0),
        builder: (context, _) {
          final state = player.playerState;
          final record = state?.currentRecord;
          final current =
              open && record is LocalRecord && record.playlist.id == playlistId;
          final playing = current && state!.isPlaying;
          return FilledButton.tonalIcon(
            onPressed: empty
                ? null
                : playing
                ? player.pause
                : current
                ? player.resume
                : onPlay,
            icon: Icon(playing ? Symbols.pause : Symbols.play_arrow, fill: 1),
            label: Text(playing ? locales.playerPause : locales.playlistPlay),
          );
        },
      ),
    );
  }
}

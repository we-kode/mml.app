import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/player/cover_accent_theme.dart';
import 'package:mml_app/components/live/live_controls.dart';
import 'package:mml_app/components/player/full_player_route.dart';
import 'package:mml_app/components/player/player_area_tabs.dart';
import 'package:mml_app/components/player/player_area_view.dart';
import 'package:mml_app/components/player/player_backdrop.dart';
import 'package:mml_app/components/player/player_controls.dart';
import 'package:mml_app/components/player/player_drag.dart';
import 'package:mml_app/components/player/player_header.dart';
import 'package:mml_app/components/player/player_title.dart';
import 'package:mml_app/components/player/player_seek_bar.dart';
import 'package:mml_app/components/player/waveform_seek_bar.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/player/player_area.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_breakpoint.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/player/player.dart';
import 'package:mml_app/view_models/records/record_actions.dart';
import 'package:mml_app/services/player/player_state.dart';
import 'package:provider/provider.dart';

/// Full screen player of the current record on a background of the colors of
/// its cover. The area of the cover can show the records played next, the
/// text or similar records instead, chosen with the tabs at the top. A
/// livestream shows its picture or loudness there. The player slides up from
/// the bottom. The button at the top left, back and dragging the player down
/// return to the mini player; the player follows the finger and springs
/// back, if it is not dragged far enough.
class FullPlayer extends StatefulWidget {
  /// Initializes the player.
  const FullPlayer({super.key});

  static Route<void>? _route;

  static int _shown = 0;

  /// Whether the player is shown, also while it slides in or out.
  static bool get isShown => _shown > 0;

  /// Opens the player above everything, if it is not shown yet.
  static void open(BuildContext context) {
    if (!(_route?.isActive ?? false)) {
      _route = FullPlayerRoute(
        player: const FullPlayer(),
        animates: !MediaQuery.disableAnimationsOf(context),
      );
      Navigator.of(context, rootNavigator: true).push(_route!);
    }
  }

  @override
  State<FullPlayer> createState() => _FullPlayerState();
}

class _FullPlayerState extends State<FullPlayer> {
  final PlayerViewModel _vm = PlayerViewModel();

  final RecordActionsViewModel _actions = RecordActionsViewModel();

  PlayerArea _area = PlayerArea.cover;

  PlayerState? _state;

  // shown, while the player slides away after the playback ended
  Record? _record;

  @override
  void initState() {
    super.initState();
    FullPlayer._shown++;
    _vm.open.addListener(_closed);
    _state = _vm.state;
  }

  @override
  void dispose() {
    FullPlayer._shown--;
    _vm.open.removeListener(_closed);
    super.dispose();
  }

  // the player ends with the playback, also from a full screen video
  void _closed() {
    if (!_vm.isOpen && mounted) {
      final route = ModalRoute.of(context);
      final navigator = Navigator.of(context);
      navigator.popUntil((r) => r == route || r.isFirst);
      if (route?.isCurrent ?? false) {
        navigator.pop();
      }
    }
  }

  void _minimize() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (state == null) {
      return const SizedBox.shrink();
    }

    return ChangeNotifierProvider<PlayerState>.value(
      value: state,
      child: PlayerDrag(
        onMinimize: _minimize,
        child: Material(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // the blur is painted once, not again while dragged
              RepaintBoundary(
                child: Selector<PlayerState, Record?>(
                  selector: (_, state) => state.currentRecord,
                  builder: (context, record, _) =>
                      PlayerBackdrop(record: record ?? _record),
                ),
              ),
              SafeArea(child: Builder(builder: _content)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final state = context.watch<PlayerState>();
    final record = _record = state.currentRecord ?? _record;
    final areas = _areas(record);
    if (!areas.contains(_area)) {
      _area = PlayerArea.cover;
    }

    final video = record is Livestream && record.hasVideo;
    final theme = Theme.of(context);
    final time = theme.textTheme.labelMedium;
    final info = CoverAccentTheme(
      record: record,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlayerTitle(record: record),
          const SizedBox(height: WkdSpace.s2),
          if (record is Livestream) ...[
            // the place of the seek bar stays free, so the title and the button
            // sit where they sit for records
            SizedBox(
              height:
                  WaveformSeekBar.height +
                  MediaQuery.textScalerOf(context)
                      .scale((time?.fontSize ?? 0) * (time?.height ?? 1)),
            ),
            const LiveControls(),
          ] else ...[
            const PlayerSeekBar(),
            const SizedBox(height: WkdSpace.s2),
            const PlayerControls(),
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= WkdBreakpoint.medium &&
            constraints.maxWidth > constraints.maxHeight;
        final media = Padding(
          padding: EdgeInsets.symmetric(
            horizontal: video && !wide ? 0 : WkdSpace.s6,
          ),
          child: PlayerAreaView(
            record: record,
            area: _area,
            repeat: state.repeat,
          ),
        );
        return Column(
          children: [
            PlayerHeader(
              record: record,
              onMinimize: _minimize,
              onClose: _vm.close,
            ),
            if (areas.length > 1)
              CoverAccentTheme(
                record: record,
                child: PlayerAreaTabs(
                  areas: areas,
                  selected: _area,
                  shuffle: state.shuffle,
                  onChanged: (area) => setState(() => _area = area),
                ),
              ),
            Expanded(
              child: wide
                  ? Row(
                      children: [
                        Expanded(child: media),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(child: info),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: media),
                        const SizedBox(height: WkdSpace.s8),
                        info,
                        const SizedBox(height: WkdSpace.s6),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  // areas offered for the record; the text only with a text, similar records
  // only if the server offers them
  List<PlayerArea> _areas(Record? record) {
    if (record == null || record is Livestream || record is LocalRecord) {
      return [PlayerArea.cover, if (record is LocalRecord) PlayerArea.upNext];
    }

    return [
      PlayerArea.cover,
      PlayerArea.upNext,
      if (record.hasTranscript) PlayerArea.transcript,
      if (_actions.supportsTranscripts) PlayerArea.similar,
    ];
  }
}

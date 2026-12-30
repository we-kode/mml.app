import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_motion.dart';
import 'package:mml_app/view_models/records/record_actions.dart';
import 'package:mml_app/views/records/download_flow.dart';

/// Star of the full player, which saves the [record] in playlists and is
/// filled, once it is saved.
class PlayerFavoriteButton extends StatefulWidget {
  /// The played record.
  final Record record;

  /// Initializes the button.
  const PlayerFavoriteButton({super.key, required this.record});

  @override
  State<PlayerFavoriteButton> createState() => _PlayerFavoriteButtonState();
}

class _PlayerFavoriteButtonState extends State<PlayerFavoriteButton> {
  late Future<bool> _saved = _load();

  Future<bool> _load() => RecordActionsViewModel().isFavorite(widget.record);

  @override
  void didUpdateWidget(PlayerFavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.record.recordId != widget.record.recordId) {
      _saved = _load();
    }
  }

  // the star grows beyond its size and settles, when it changes
  static final Animatable<double> _pop = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.6,
        end: 1.25,
      ).chain(CurveTween(curve: WkdMotion.enter)),
      weight: 60,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.25,
        end: 1.0,
      ).chain(CurveTween(curve: WkdMotion.change)),
      weight: 40,
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _saved,
      builder: (context, snapshot) {
        final saved = snapshot.data ?? false;
        return IconButton(
          tooltip: AppLocalizations.of(context)!.playerSave,
          isSelected: saved,
          // a saved record changes its playlists, others are saved
          onPressed: () async {
            if (saved) {
              await DownloadFlow.editPlaylists(widget.record, context);
            } else {
              await DownloadFlow.downloadRecords([widget.record], context);
            }
            if (mounted) {
              setState(() => _saved = _load());
            }
          },
          // the star pops, when the record is saved
          icon: AnimatedSwitcher(
            duration: WkdMotion.of(context, WkdMotion.medium),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: animation.drive(_pop),
                child: child,
              ),
            ),
            child: Icon(
              Symbols.star_rounded,
              key: ValueKey(saved),
              fill: saved ? 1 : 0,
            ),
          ),
        );
      },
    );
  }
}

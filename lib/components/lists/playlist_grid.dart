import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/cover_mosaic.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/models/common/selected_items_action.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Playlists as grid of cards with the covers of their records, below the
/// search field. A tap opens a playlist, a long press selects it for the
/// actions of the app bar.
class PlaylistGrid extends StatefulWidget {
  /// Search of the playlists by their names.
  final Filter filter;

  /// Loads the playlists matching a search.
  final Future<List<Playlist>> Function(String? filter) load;

  /// Loads the records of a playlist.
  final Future<List<Record>> Function(int playlistId) records;

  /// Opens a playlist.
  final ValueChanged<Playlist> onOpen;

  /// Selection shown in the app bar with the action to delete.
  final SelectedItemsAction? selectedItemsAction;

  /// Action of the app bar, which exports the selected playlists.
  final ExportAction? exportAction;

  /// Called with the selected playlists, whenever the selection changes.
  final ValueChanged<List<Playlist>> onSelectionChanged;

  /// Runs the action with the id for the selected playlists. Returns, whether
  /// the selection ends.
  final Future<bool> Function(String actionId, List<Playlist> selected)
  onAction;

  /// Value whose notifications load the playlists again.
  final Listenable? reloadTrigger;

  /// Initializes the grid.
  const PlaylistGrid({
    super.key,
    required this.filter,
    required this.load,
    required this.records,
    required this.onOpen,
    required this.onSelectionChanged,
    required this.onAction,
    this.selectedItemsAction,
    this.exportAction,
    this.reloadTrigger,
  });

  @override
  State<PlaylistGrid> createState() => _PlaylistGridState();
}

class _PlaylistGridState extends State<PlaylistGrid> {
  /// Smallest width of a card (10rem).
  static const double _cardWidth = WkdSpace.s4 * 10;

  late Future<List<Playlist>> _playlists = _load();

  final Map<int, Future<List<Record>>> _records = {};

  List<Playlist> _selected = [];

  @override
  void initState() {
    super.initState();
    widget.filter.addListener(_reload);
    widget.reloadTrigger?.addListener(_reload);
    widget.selectedItemsAction?.addListener(_selectionActionChanged);
    widget.exportAction?.addListener(_selectionActionChanged);
    // a selection left open, e.g. when the page was changed, is not shown again
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.selectedItemsAction?.clear(),
    );
  }

  @override
  void dispose() {
    widget.filter.removeListener(_reload);
    widget.reloadTrigger?.removeListener(_reload);
    widget.selectedItemsAction?.removeListener(_selectionActionChanged);
    widget.exportAction?.removeListener(_selectionActionChanged);
    super.dispose();
  }

  Future<List<Playlist>> _load() => widget.load(widget.filter.textFilter);

  void _reload() => setState(() {
    _records.clear();
    _playlists = _load();
  });

  bool _isSelected(Playlist playlist) =>
      _selected.any((selected) => selected.id == playlist.id);

  void _toggle(Playlist playlist) {
    setState(
      () => _selected = _isSelected(playlist)
          ? _selected.where((selected) => selected.id != playlist.id).toList()
          : [..._selected, playlist],
    );
    final action = widget.selectedItemsAction!;
    if (!action.enabled) {
      action.enabled = true;
    }
    action.count = _selected.length;
    widget.onSelectionChanged(_selected);
  }

  // the app bar ended the selection or called one of its actions
  Future<void> _selectionActionChanged() async {
    final action = widget.selectedItemsAction;
    if (action == null || !action.enabled) {
      if (_selected.isNotEmpty) {
        setState(() => _selected = []);
      }
      widget.onSelectionChanged(const []);
      return;
    }

    final export = widget.exportAction;
    final actionId = action.actionPerformed
        ? SelectedItemsAction.actionId
        : export?.actionPerformed ?? false
        ? ExportAction.actionId
        : null;
    if (actionId == null) {
      return;
    }

    action.actionPerformedFinished();
    export?.actionPerformedFinished();
    if (await widget.onAction(actionId, _selected) && mounted) {
      action.clear();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: FutureBuilder<List<Playlist>>(
            future: _playlists,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              final playlists = snapshot.data ?? [];
              if (playlists.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Symbols.folder_special, size: WkdSpace.s12),
                      const SizedBox(height: WkdSpace.s2),
                      Text(locales.noData, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                );
              }

              return GridView.extent(
                maxCrossAxisExtent: _cardWidth * 1.5,
                childAspectRatio: 0.8,
                padding: const EdgeInsets.all(WkdSpace.s4),
                mainAxisSpacing: WkdSpace.s4,
                crossAxisSpacing: WkdSpace.s4,
                children: [
                  for (final playlist in playlists) _card(context, playlist),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, Playlist playlist) {
    final theme = Theme.of(context);
    final name = playlist.name ?? '';
    final records = _records[playlist.id!] ??= widget.records(playlist.id!);
    final selecting = widget.selectedItemsAction?.enabled ?? false;
    final selected = _isSelected(playlist);
    final colors = theme.colorScheme;
    final card = Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      color: selected ? colors.secondaryContainer : null,
      child: InkWell(
        onTap: () => selecting ? _toggle(playlist) : widget.onOpen(playlist),
        onLongPress: widget.selectedItemsAction == null
            ? null
            : () => _toggle(playlist),
        child: Padding(
          padding: const EdgeInsets.all(WkdSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: FutureBuilder<List<Record>>(
                    future: records,
                    builder: (context, snapshot) => Stack(
                      children: [
                        CoverMosaic(records: snapshot.data ?? const []),
                        if (selecting)
                          Positioned(
                            left: WkdSpace.s2,
                            top: WkdSpace.s2,
                            child: _mark(colors, selected),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: WkdSpace.s2),
              Tooltip(
                message: name,
                // a long press selects the playlist, also on its name
                triggerMode: TooltipTriggerMode.manual,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected ? colors.onSecondaryContainer : null,
                  ),
                ),
              ),
              FutureBuilder<List<Record>>(
                future: records,
                builder: (context, snapshot) => Text(
                  AppLocalizations.of(context)!
                      .playlistRecordCount(snapshot.data?.length ?? 0),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(selected: selecting ? selected : null, child: card);
  }

  // the choice is not only shown by the color of the card
  Widget _mark(ColorScheme colors, bool selected) => DecoratedBox(
    decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
    child: Icon(
      selected ? Symbols.check_circle : Symbols.circle,
      fill: selected ? 1 : 0,
      color: selected ? colors.primary : colors.onSurfaceVariant,
    ),
  );
}

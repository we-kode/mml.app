import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/cover_mosaic.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/filter.dart';
import 'package:mml_app/models/playlist.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Playlists as grid of cards with the covers of their records, below the
/// search field. A tap opens a playlist, a long press edits it.
class PlaylistGrid extends StatefulWidget {
  /// Search of the playlists by their names.
  final Filter filter;

  /// Loads the playlists matching a search.
  final Future<List<Playlist>> Function(String? filter) load;

  /// Loads the records of a playlist.
  final Future<List<Record>> Function(int playlistId) records;

  /// Opens a playlist.
  final ValueChanged<Playlist> onOpen;

  /// Edits a playlist and returns, whether it changed.
  final Future<bool> Function(Playlist playlist) onEdit;

  /// Value whose notifications load the playlists again.
  final Listenable? reloadTrigger;

  /// Initializes the grid.
  const PlaylistGrid({
    super.key,
    required this.filter,
    required this.load,
    required this.records,
    required this.onOpen,
    required this.onEdit,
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

  @override
  void initState() {
    super.initState();
    widget.filter.addListener(_reload);
    widget.reloadTrigger?.addListener(_reload);
  }

  @override
  void dispose() {
    widget.filter.removeListener(_reload);
    widget.reloadTrigger?.removeListener(_reload);
    super.dispose();
  }

  Future<List<Playlist>> _load() => widget.load(widget.filter.textFilter);

  void _reload() => setState(() {
    _records.clear();
    _playlists = _load();
  });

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
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => widget.onOpen(playlist),
        onLongPress: () async {
          if (await widget.onEdit(playlist)) {
            _reload();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(WkdSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: FutureBuilder<List<Record>>(
                    future: records,
                    builder: (context, snapshot) =>
                        CoverMosaic(records: snapshot.data ?? const []),
                  ),
                ),
              ),
              const SizedBox(height: WkdSpace.s2),
              Tooltip(
                message: name,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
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
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

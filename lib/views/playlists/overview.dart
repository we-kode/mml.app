import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/views/records/download_flow.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/lists/async_list_view.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/components/common/expandable_fab.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/components/lists/playlist_grid.dart';
import 'package:mml_app/components/lists/playlist_header.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/common/filter.dart';
import 'package:mml_app/models/common/action_export.dart';
import 'package:mml_app/models/records/local_record.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/models/common/subfilter.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:mml_app/view_models/playlists/states.dart';
import 'package:mml_app/views/playlists/edit.dart';
import 'package:mml_app/views/playlists/not_downloaded.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

/// Overview screen of the playlists of the music lib.
class PlaylistScreen extends StatelessWidget {
  /// App bar of the playlist overview screen.
  final FilterAppBar? appBar;

  /// Id of actual playlist
  final int? playlistId;

  /// Initializes the instance.
  const PlaylistScreen({super.key, this.appBar, this.playlistId});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PlaylistViewModel>(
      create: (context) => PlaylistViewModel(),
      builder: (context, _) {
        var vm = Provider.of<PlaylistViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(context, playlistId),
          builder: (context, _) {
            return ListenableBuilder(
              listenable: vm,
              builder: (context, _) {
                _showViewSwitch(context, vm);
                final subactions = <ActionButton>[
                  ActionButton(
                    icon: const Icon(Symbols.upload),
                    label: vm.locales.importPlaylist,
                    onPressed: () async {
                      final selected = await FilePicker.pickFile(
                        type: Platform.isIOS ? FileType.any : FileType.custom,
                        allowedExtensions: Platform.isIOS ? null : ['mml'],
                      );

                      if (selected == null) {
                        return;
                      }

                      var notDownloaded = await vm.import(
                        selected,
                        download: (records, playlist) => DownloadFlow.download(
                          records,
                          context,
                          playlist: playlist,
                        ),
                        isActive: () => context.mounted,
                      );
                      vm.update();

                      if (notDownloaded.isEmpty) {
                        return;
                      }

                      if (!context.mounted) {
                        return;
                      }

                      final state = await showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return NotDownloadedDialog(records: notDownloaded);
                        },
                      );
                      if (state == EditState.save) {
                        vm.update();
                      }
                    },
                  ),
                  ActionButton(
                    icon: const Icon(Symbols.create_new_folder),
                    label: vm.locales.addPlaylist,
                    onPressed: () async {
                      final state = await showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (BuildContext context) {
                          return const PlaylistEditDialog(playlistId: null);
                        },
                      );
                      if (state == EditState.save) {
                        vm.update();
                      }
                    },
                  ),
                ];
                Future<bool> editPlaylist(ModelBase item) async {
                  var playlistId = (item as Playlist).id;
                  final state = await showDialog(
                    barrierDismissible: false,
                    context: context,
                    builder: (BuildContext context) {
                      return PlaylistEditDialog(playlistId: playlistId);
                    },
                  );

                  if (state == EditState.delete && playlistId != null) {
                    await vm.deletePlaylist(playlistId);
                  }

                  return state == EditState.save || state == EditState.delete;
                }

                void selectionChanged(List<ModelBase> selected) =>
                    _showPlaylistActions(context, vm, selected, editPlaylist);
                // exports or deletes the selected items
                Future<bool> runAction(
                  String actionId,
                  List<ModelBase?> selected,
                ) async {
                  if (actionId == ExportAction.actionId) {
                    vm.exportRecords(selected, context);
                    return true;
                  }

                  final shouldDelete = await showDeleteDialog(context);
                  if (shouldDelete) {
                    await vm.deleteRecords(selected);
                  }
                  return shouldDelete;
                }

                if (playlistId == null && vm.grid) {
                  return Scaffold(
                    body: PlaylistGrid(
                      filter: appBar?.filter ?? Filter(),
                      load: vm.playlists,
                      records: vm.records,
                      reloadTrigger: vm,
                      onOpen: vm.navigate,
                      selectedItemsAction: appBar?.listAction,
                      exportAction: appBar?.exportAction,
                      onSelectionChanged: selectionChanged,
                      onAction: runAction,
                    ),
                    floatingActionButton: ExpandableFab(children: subactions),
                  );
                }

                return AsyncListView(
                  selectedItemsAction: appBar?.listAction,
                  exportAction: appBar?.exportAction,
                  filter: appBar?.filter,
                  header: playlistId == null
                      ? null
                      : PlaylistHeader(
                          playlistId: playlistId!,
                          records: vm.records(playlistId!),
                          onPlay: vm.playAll,
                          onShuffle: () => vm.playAll(shuffle: true),
                        ),
                  showAddButton: true,
                  reloadTrigger: vm,
                  subactions: playlistId != null ? null : subactions,
                  onSelectionChanged: selectionChanged,
                  activeItem: vm.playingRecord,
                  onActiveItemChanged: vm.playingRecordChanges,
                  onMultiSelect: (actionId, selected) =>
                      runAction(actionId, selected as List<ModelBase?>),
                  loadData: vm.load,
                  openItemFunction:
                      (ModelBase item, String? filter, Subfilter? subfilter) {
                        if (item is LocalRecord) {
                          vm.playRecord(item, filter, null);
                        } else if (item is Playlist) {
                          vm.navigate(item);
                        }
                      },
                );
              },
            );
          },
        );
      },
    );
  }

  // a single selected playlist can be played and edited from the app bar
  void _showPlaylistActions(
    BuildContext context,
    PlaylistViewModel vm,
    List<ModelBase> selected,
    Future<bool> Function(ModelBase item) edit,
  ) {
    final bar = appBar;
    if (bar == null) {
      return;
    }

    final playlist = selected.length == 1 && selected.single is Playlist
        ? selected.single as Playlist
        : null;
    bar.selectionActions.value = [
      if (playlist != null) ...[
        IconButton(
          tooltip: AppLocalizations.of(context)!.playlistPlay,
          onPressed: () {
            bar.listAction?.clear();
            vm.playAll(playlistId: playlist.id);
          },
          icon: const Icon(Symbols.play_arrow, fill: 1),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.editPlaylist,
          onPressed: () async {
            bar.listAction?.clear();
            if (await edit(playlist)) {
              vm.update();
            }
          },
          icon: const Icon(Symbols.edit),
        ),
      ],
    ];
  }

  // the switch of the view sits in the app bar next to the search
  void _showViewSwitch(BuildContext context, PlaylistViewModel vm) {
    final bar = appBar;
    final key = ValueKey(vm.grid);
    if (playlistId != null ||
        bar == null ||
        bar.pageActions.value.firstOrNull?.key == key) {
      return;
    }

    final viewSwitch = KeyedSubtree(key: key, child: _viewSwitch(context, vm));
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => bar.pageActions.value = [viewSwitch],
    );
  }

  // switches the playlists between list and grid
  Widget _viewSwitch(BuildContext context, PlaylistViewModel vm) {
    final locales = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: vm.grid ? locales.showAsList : locales.showAsGrid,
      onPressed: () => vm.setGrid(!vm.grid),
      icon: Icon(vm.grid ? Symbols.view_list : Symbols.grid_view),
    );
  }
}

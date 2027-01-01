import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/extensions/common/required_label.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/view_models/playlists/edit.dart';
import 'package:mml_app/view_models/playlists/states.dart';
import 'package:provider/provider.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// View of the create/edit dialog for playlists.
class PlaylistEditDialog extends StatelessWidget {
  /// Id of the playlist to edit or null if a new playlist should be created.
  final int? playlistId;

  /// Initializes the view for the playlist create/edit dialog.
  const PlaylistEditDialog({super.key, required this.playlistId});

  /// Builds the user create/edit dialog.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PlaylistEditDialogViewModel>(
      create: (context) => PlaylistEditDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<PlaylistEditDialogViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;

        return AlertDialog(
          title: playlistId == null
              ? Text(locales.addPlaylist)
              : Row(
                  children: [
                    Expanded(child: Text(locales.editPlaylist)),
                    _deleteButton(context),
                  ],
                ),
          content: FutureBuilder(
            future: vm.init(context, playlistId),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [CircularProgressIndicator()],
                );
              }

              return snapshot.data!
                  ? _createEditForm(context, vm)
                  : Container();
            },
          ),
          actions: _createActions(context, vm),
        );
      },
    );
  }

  Widget _deleteButton(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return Consumer<PlaylistEditDialogViewModel>(
      builder: (context, vm, child) => IconButton(
        tooltip: locales.remove,
        color: Theme.of(context).colorScheme.error,
        icon: const Icon(Symbols.delete),
        onPressed: vm.playlistLoadedSuccessfully && !vm.saving
            ? () async {
                var delete = await showDeleteDialog(
                  context,
                  message: locales.playlistDeleteConfirmation,
                );
                if (delete && context.mounted) {
                  Navigator.pop(context, EditState.delete);
                }
              }
            : null,
      ),
    );
  }

  /// Creates the edit form that should be shown in the dialog.
  Widget _createEditForm(BuildContext context, PlaylistEditDialogViewModel vm) {
    return Form(
      key: vm.formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Consumer<PlaylistEditDialogViewModel>(
            builder: (context, value, child) {
              return TextFormField(
                initialValue: vm.playlist.name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: vm.locales.playlistName.required,
                ),
                onSaved: (String? name) {
                  vm.clearBackendErrors(vm.nameField);
                  vm.playlist.name = name;
                },
                onChanged: (String? name) {
                  vm.clearBackendErrors(vm.nameField);
                  vm.playlist.name = name;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: vm.validateName,
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    PlaylistEditDialogViewModel vm,
  ) async {
    final navigator = Navigator.of(context);
    if (await vm.savePlaylist()) {
      navigator.pop(EditState.save);
    }
  }

  /// Creates a list of action widgets that should be shown at the bottom of the
  /// edit dialog.
  List<Widget> _createActions(
    BuildContext context,
    PlaylistEditDialogViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;

    return [
      TextButton(
        onPressed: () => Navigator.pop(context, EditState.cancel),
        child: Text(locales.cancel),
      ),
      Consumer<PlaylistEditDialogViewModel>(
        builder: (context, value, child) {
          // the button keeps its width while it shows the progress
          return FilledButton(
            onPressed: value.playlistLoadedSuccessfully && !value.saving
                ? () => _save(context, vm)
                : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: value.saving ? 0 : 1,
                  child: Text(locales.save),
                ),
                if (value.saving)
                  const SizedBox.square(
                    dimension: WkdSpace.s4,
                    child: CircularProgressIndicator(
                      strokeWidth: WkdSpace.s1 / 2,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ];
  }
}

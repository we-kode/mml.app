import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/disposable_notifier.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/models/playlists/playlist.dart';
import 'package:mml_app/services/db/playlist_db.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:sqflite/sqflite.dart';

/// ViewModel of the create/edit dialog for playlists.
class PlaylistEditDialogViewModel extends ChangeNotifier
    with DisposableNotifier, InitOnce {
  /// [PlaylistDBService] that handles the requests to the database.
  final PlaylistDBService _service = PlaylistDBService.getInstance();

  /// Key of the user edit form.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Name of name field in the errors response.
  final String nameField = 'Name';

  /// Playlist model for creation or modification.
  late Playlist playlist;

  /// Flag that indicates whether the playlist is successful loaded.
  bool playlistLoadedSuccessfully = false;

  /// Map of errors from the database.
  Map<String, List<String>> errors = {};

  /// Initializes the ViewModel and loads the user with the given [playlistId] or
  /// creates an new playlist model if the id is not passed. Repeated calls
  /// return the first result.
  Future<bool> init(BuildContext context, int? playlistId) =>
      initOnce(context, () => _initialize(context, playlistId));

  Future<bool> _initialize(BuildContext context, int? playlistId) async {
    if (playlistId == null) {
      return Future.microtask(() {
        playlist = Playlist();
        playlistLoadedSuccessfully = true;
        notifyListeners();
        return true;
      });
    }

    var nav = Navigator.of(context);
    playlist = await _service.getPlaylist(playlistId);
    if (playlist.id == null) {
      var messenger = MessengerService.getInstance();
      messenger.showMessage(messenger.notFound);
      nav.pop(true);
      return false;
    }
    playlistLoadedSuccessfully = true;
    notifyListeners();

    return true;
  }

  /// Validates the given [name] and returns an error message or null if
  /// the name is valid.
  String? validateName(String? name) {
    var error = (name ?? '').isNotEmpty ? null : locales.invalidDisplayName;
    return _addBackendErrors(nameField, error);
  }

  /// Clears the errors from the backend for the field with the passed
  /// [fieldName].
  void clearBackendErrors(String fieldName) {
    errors.remove(fieldName);
  }

  /// Whether the playlist is being saved; the save button shows the progress.
  bool saving = false;

  /// Saves (creates or updates) the playlist and returns whether it was saved.
  Future<bool> savePlaylist() async {
    if (saving ||
        !playlistLoadedSuccessfully ||
        !formKey.currentState!.validate()) {
      return false;
    }

    formKey.currentState!.save();
    saving = true;
    notifyListeners();

    var saved = false;

    try {
      await (playlist.id != null
          ? _service.updatePlaylist(playlist)
          : _service.createPlaylist(playlist));
      saved = true;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        errors = Map.from({
          nameField: List<String>.from([
            locales.playlistUniqueConstraintFailed,
          ]),
        });
        formKey.currentState!.validate();
      }
    } finally {
      saving = false;
      if (!saved) {
        notifyListeners();
      }
    }
    return saved;
  }

  /// Adds errors from backend for passed [fieldName] to the [error] string
  /// divided by new lines and returns the extended error string.
  String? _addBackendErrors(String fieldName, String? error) {
    if (errors.containsKey(fieldName) && errors[fieldName]!.isNotEmpty) {
      error = (error != null ? '$error\n' : '');
      error += errors[fieldName]!.join("\n");
    }

    return error;
  }
}

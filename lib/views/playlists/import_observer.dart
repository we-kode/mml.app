import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/common/foreground_observer_state.dart';
import 'package:mml_app/view_models/playlists/import.dart';
import 'package:mml_app/views/playlists/not_downloaded.dart';
import 'package:mml_app/views/records/download_flow.dart';

/// Observer to handle imports from mml files when clicked extern.
class ImportObserver extends StatefulWidget {
  const ImportObserver({super.key});

  @override
  ImportObserverState createState() => ImportObserverState();
}

/// State of the [ImportObserver].
class ImportObserverState extends ForegroundObserverState<ImportObserver> {
  final ImportViewModel _vm = ImportViewModel();

  /// Imports the file the app was opened with.
  @override
  Future<void> onForeground() async {
    final content = await _vm.openedFile();
    if (content == null || !mounted) {
      return;
    }

    final notDownloaded = await _vm.import(
      content,
      download: (records, playlist) =>
          DownloadFlow.download(records, context, playlist: playlist),
      isActive: () => mounted,
    );
    if (notDownloaded.isEmpty || !mounted) {
      return;
    }

    await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => NotDownloadedDialog(records: notDownloaded),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/playlists/import.dart';
import 'package:mml_app/views/playlists/not_downloaded.dart';

/// Observer to handle imports from mml files when clicked extern.
class ImportObserver extends StatefulWidget {
  const ImportObserver({super.key});

  @override
  ImportObserverState createState() => ImportObserverState();
}

/// State of the [ImportObserver].
class ImportObserverState extends State<ImportObserver>
    with WidgetsBindingObserver {
  final ImportViewModel _vm = ImportViewModel();

  @override
  void initState() {
    super.initState();
    getOpenFileUrl();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      getOpenFileUrl();
    }
  }

  /// Imports the file the app was opened with.
  Future<void> getOpenFileUrl() async {
    final content = await _vm.openedFile();
    if (content == null || !mounted) {
      return;
    }

    final notDownloaded = await _vm.import(context, content);
    if (notDownloaded.isEmpty || !mounted) {
      return;
    }

    await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => NotDownloadedDialog(records: notDownloaded),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

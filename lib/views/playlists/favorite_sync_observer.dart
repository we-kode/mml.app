import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/views/records/download_flow.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/view_models/playlists/favorite_sync.dart';
import 'package:mml_app/views/playlists/not_downloaded.dart';

/// Observer, which synchronizes the favorites with the server on start and resume and offers to download transferred favorites.
/// On start it also loads the missing covers of saved records.
class FavoriteSyncObserver extends StatefulWidget {
  /// Initializes the observer.
  const FavoriteSyncObserver({super.key});

  @override
  FavoriteSyncObserverState createState() => FavoriteSyncObserverState();
}

/// State of the [FavoriteSyncObserver].
class FavoriteSyncObserverState extends State<FavoriteSyncObserver>
    with WidgetsBindingObserver {
  final FavoriteSyncViewModel _vm = FavoriteSyncViewModel();
  bool _offering = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vm.start(_offerDownload);
    _synchronize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vm.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _synchronize();
    }
  }

  Future _synchronize() async {
    await _vm.synchronize();
    await _offerDownload();
  }

  Future _offerDownload() async {
    final pending = await _vm.pending();
    if (_offering || pending.isEmpty || !mounted) {
      return;
    }

    _offering = true;
    final locales = AppLocalizations.of(context)!;
    try {
      final download = await showConfirmDialog(
        context,
        title: locales.transferredFavorites,
        message: locales.downloadTransferredFavorites(pending.length),
        action: locales.now,
        cancel: locales.later,
      );
      if (!download || !mounted) {
        return;
      }

      final result = await _vm.download(
        pending,
        (records, playlist) async => mounted
            ? DownloadFlow.download(records, context, playlist: playlist)
            : null,
      );
      if (result.incomplete) {
        _vm.showMessage(locales.favoritesDownloadFailed);
      }

      final notAvailable = result.notAvailable;
      if (notAvailable.isNotEmpty && mounted) {
        await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => NotDownloadedDialog(records: notAvailable),
        );
      }
    } catch (_) {
      _vm.showMessage(locales.favoritesDownloadFailed);
    } finally {
      _offering = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

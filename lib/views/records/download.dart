import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/view_models/records/download.dart';
import 'package:provider/provider.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// View of the download dialog for records.
class RecordDownloadDialog extends StatelessWidget {
  /// Records to be downloaded.
  final List<ModelBase?> records;

  /// Playlists where the records should be added into.
  final List<dynamic> playlists;

  /// Initializes the view for the records download dialog.
  const RecordDownloadDialog({
    super.key,
    required this.records,
    required this.playlists,
  });

  /// Builds the records download dialog.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordsDownloadDialogViewModel>(
      create: (context) => RecordsDownloadDialogViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RecordsDownloadDialogViewModel>(
          context,
          listen: false,
        );
        var locales = AppLocalizations.of(context)!;
        final navigator = Navigator.of(context);

        return AlertDialog(
          title: Text(locales.download),
          content: FutureBuilder(
            future: vm.init(
              context,
              records,
              playlists,
              onFinished: navigator.pop,
            ),
            builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
              if (!snapshot.hasData) {
                return const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [CircularProgressIndicator()],
                );
              }

              return snapshot.data!
                  ? _createDownloadContent(context, vm)
                  : Container();
            },
          ),
          actions: _createActions(context, vm),
        );
      },
    );
  }

  /// Creates the download content that should be shown in the dialog.
  Widget _createDownloadContent(
    BuildContext context,
    RecordsDownloadDialogViewModel vm,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<RecordsDownloadDialogViewModel>(
          builder: (context, value, child) {
            final theme = Theme.of(context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: WkdSpace.s2,
              children: [
                Row(
                  spacing: WkdSpace.s2,
                  children: [
                    Expanded(
                      child: Text(
                        value.downloadFileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      '${value.downloadProgress} %',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: value.downloadProgress / 100),
                  duration: const Duration(milliseconds: 250),
                  builder: (context, progress, _) => LinearProgressIndicator(
                    value: progress,
                    minHeight: WkdSpace.s1,
                    borderRadius: BorderRadius.circular(WkdShape.full),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Creates a list of action widgets that should be shown at the bottom of the dialog.
  List<Widget> _createActions(
    BuildContext context,
    RecordsDownloadDialogViewModel vm,
  ) {
    var locales = AppLocalizations.of(context)!;

    return [
      TextButton(
        onPressed: () {
          vm.cancel();
          Navigator.pop(context);
        },
        child: Text(locales.cancel),
      ),
    ];
  }
}

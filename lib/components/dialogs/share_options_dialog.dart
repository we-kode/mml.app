import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/filter/filter_dialog_frame.dart';
import 'package:mml_app/components/dialogs/share_options_fields.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share/share_options.dart';
import 'package:mml_app/theme/wkd_space.dart';

/// Dialog to configure a share link before it is created. Pops the chosen
/// [ShareOptions] and whether they are used as defaults from now on.
class ShareOptionsDialog extends StatefulWidget {
  /// The options the dialog starts with.
  final ShareOptions options;

  /// Initializes the dialog.
  const ShareOptionsDialog({super.key, required this.options});

  @override
  State<ShareOptionsDialog> createState() => _ShareOptionsDialogState();
}

class _ShareOptionsDialogState extends State<ShareOptionsDialog> {
  bool _useAsDefault = false;

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;

    // full screen on phones like the filters, a dialog on larger screens
    return FilterDialogFrame(
      title: locales.shareDownloadLink,
      applyLabel: locales.share,
      fixedHeight: false,
      onApply: () => Navigator.pop(context, (widget.options, _useAsDefault)),
      child: SingleChildScrollView(
        // room for the label of the field above its frame
        padding: const EdgeInsets.only(top: WkdSpace.s2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShareOptionsFields(options: widget.options),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(locales.shareUseAsDefault),
              value: _useAsDefault,
              onChanged: (value) => setState(() => _useAsDefault = value!),
            ),
          ],
        ),
      ),
    );
  }
}

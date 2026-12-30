import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/components/dialogs/share_options_dialog.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/share/share_check.dart';
import 'package:mml_app/models/share/share_options.dart';

/// Dialogs of sharing a download link of the selected records.
abstract final class ShareDialogs {
  /// Lets the user choose the [options] of the link. Returns the options and
  /// whether they are used as defaults, or null, if the user cancelled.
  static Future<(ShareOptions, bool)?> options(
    BuildContext context,
    ShareOptions options,
  ) => showDialog<(ShareOptions, bool)>(
    context: context,
    barrierDismissible: false,
    builder: (context) => ShareOptionsDialog(options: options),
  );

  /// Asks whether only the shareable part of the selection is shared.
  static Future<bool> confirmPartial(
    BuildContext context,
    ShareCheck check,
  ) async {
    final locales = AppLocalizations.of(context)!;
    return showConfirmDialog(
      context,
      title: locales.shareDownloadLink,
      message: locales.sharePartial(check.shareable, check.total),
      action: locales.share,
    );
  }
}

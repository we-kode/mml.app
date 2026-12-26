import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Asks to confirm an action with the [title] and the [message]. The
/// confirming button is named with the [action] and colored as error, if the
/// action is [destructive]. The [cancel] label replaces the default one.
/// Returns true, if the action is confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  String? cancel,
  bool destructive = false,
}) async {
  var locales = AppLocalizations.of(context)!;
  var confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      var colors = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel ?? locales.cancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Shows a confirmation dialog for deletion. A custom [message] replaces the
/// default confirmation text.
Future<bool> showDeleteDialog(BuildContext context, {String? message}) {
  var locales = AppLocalizations.of(context)!;
  return showConfirmDialog(
    context,
    title: locales.remove,
    message: message ?? locales.deleteConfirmation,
    action: locales.remove,
    destructive: true,
  );
}

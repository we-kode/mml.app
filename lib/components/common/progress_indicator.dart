import 'package:material_ui/material_ui.dart';
import 'package:mml_app/services/common/router.dart';

/// Runs the [action] under a progress overlay, which prevents user
/// interaction until it ends, also if it fails. Never use it while a form is
/// open, the form shows its progress in its button instead.
Future<T> withProgress<T>(Future<T> Function() action) async {
  final navigator = RouterService.getInstance().navigatorKey.currentState!;
  showDialog(
    barrierDismissible: false,
    context: navigator.context,
    builder: (BuildContext context) =>
        const Center(child: CircularProgressIndicator()),
  );
  try {
    return await action();
  } finally {
    navigator.pop();
  }
}

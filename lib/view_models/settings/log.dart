import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';

/// View model of a license detail screen.
class LogViewModel extends ChangeNotifier with InitOnce {
  /// Route of the license screen.
  static String route = '/log';

  // Content of the log file.
  String? content;

  /// Initialize the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context, String filename) =>
      initOnce(context, () => _initialize(filename));

  Future<bool> _initialize(String filename) async {
    return Future<bool>.microtask(() async {
      final file = File(filename);
      content = await file.readAsString();
      return true;
    });
  }
}

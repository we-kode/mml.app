import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/common/app_bar_action.dart';
import 'package:mml_app/models/share/share_action.dart';

/// Action of the app bar, which exports the selected items.
class ExportAction extends AppBarAction {
  /// Id of the action.
  static const String actionId = "AppBarAction_Export";

  @override
  String get id => actionId;

  /// The share icon of the platform.
  @override
  final Icon icon = Icon(ShareAction.iconData);
}

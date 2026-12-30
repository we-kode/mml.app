import 'package:mml_app/models/common/app_bar_action.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Action of the app bar that shares a download link of the selected records.
class ShareAction extends AppBarAction {
  /// Identifier of the action.
  static const String actionId = 'AppBarAction_Share';

  bool _visible = false;

  @override
  String get id => actionId;

  /// The share icon of the platform.
  static IconData get iconData => defaultTargetPlatform == TargetPlatform.iOS
      ? Symbols.ios_share
      : Symbols.share;

  @override
  final Icon icon = Icon(iconData);

  /// Whether the selected records can be shared and the action is shown.
  bool get visible => _visible;

  set visible(bool visible) {
    if (_visible == visible) {
      return;
    }

    _visible = visible;
    notifyListeners();
  }

  @override
  void clear() {
    _visible = false;
    super.clear();
  }
}

import 'package:mml_app/models/common/app_bar_action.dart';
import 'package:material_ui/material_ui.dart';

/// Main action of the app bar for the selected items of a list, which also
/// holds, whether items are selected and how many.
class SelectedItemsAction extends AppBarAction {
  /// Id of the action.
  static const String actionId = 'AppBarAction_SelectedItems';

  /// The actual count of selected items.
  int _count = 0;

  /// True, if the action is enabled and can be called.
  bool _selectionEnabled = false;

  /// Returns the actual count of selected items.
  int get count => _count;

  @override
  final Icon icon;

  @override
  String get id => actionId;

  /// True, if the parent list of this action should be reloaded after action performed.
  final bool reload;

  /// Creates instants of the action.
  SelectedItemsAction(this.icon, {this.reload = false});

  /// Updates the [count].
  set count(int count) {
    _count = count;
    notifyListeners();
  }

  /// Returns if the action is enabled and can be called or not.
  bool get enabled => _selectionEnabled;

  /// Updates [enabled].
  set enabled(bool enabled) {
    _selectionEnabled = enabled;
    notifyListeners();
  }

  @override
  void clear() {
    _count = 0;
    _selectionEnabled = false;
    super.clear();
  }
}

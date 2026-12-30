import 'package:material_ui/material_ui.dart';

/// Action of the app bar for the selected items of a list. The app bar marks
/// it as performed and the list runs it.
abstract class AppBarAction extends ChangeNotifier {
  /// Identifier of the action.
  String get id;

  /// Icon of the action, shown in the app bar.
  Icon get icon;

  bool _actionPerformed = false;

  /// Whether the user pressed the action.
  bool get actionPerformed => _actionPerformed;

  set actionPerformed(bool actionPerformed) {
    _actionPerformed = actionPerformed;
    notifyListeners();
  }

  /// Resets the action to its initial state.
  @mustCallSuper
  void clear() {
    _actionPerformed = false;
    notifyListeners();
  }

  /// Marks the performed action as finished.
  void actionPerformedFinished() {
    _actionPerformed = false;
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/client/privacy_choices.dart';
import 'package:mml_app/services/client/privacy_consent.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/view_models/main/main.dart';

/// View model of the privacy consent, which the user answers before the app
/// opens.
class PrivacyConsentViewModel extends ChangeNotifier with InitOnce {
  /// Route of the privacy consent.
  static const String route = '/privacyConsent';

  final Future<void> Function(PrivacyChoices choices) _answer;

  final Future<void> Function() _open;

  bool _answered = false;

  /// Whether the user chooses single options instead of agreeing to all.
  bool customizing = false;

  /// Options chosen by the user. All are off, until the user turns them on.
  PrivacyChoices choices = const PrivacyChoices();

  /// Initializes the view model. Storing the [answer] and to [open] the app
  /// afterwards can be replaced in tests.
  PrivacyConsentViewModel({
    Future<void> Function(PrivacyChoices choices)? answer,
    Future<void> Function()? open,
  }) : _answer = answer ?? PrivacyConsentService.getInstance().answer,
       _open =
           open ??
           (() => RouterService.getInstance().pushReplacementNamed(
             MainViewModel.route,
           ));

  /// Shows the single options or returns to the overview.
  void customize(bool value) {
    customizing = value;
    notifyListeners();
  }

  /// Changes the chosen options to the [value].
  void choose(PrivacyChoices value) {
    choices = value;
    notifyListeners();
  }

  /// Agrees to all options and opens the app.
  Future<void> agree() => _finish(PrivacyChoices.all);

  /// Applies only the chosen options and opens the app.
  Future<void> done() => _finish(choices);

  Future<void> _finish(PrivacyChoices value) async {
    if (_answered) {
      return;
    }

    _answered = true;
    try {
      await _answer(value);
      await _open();
    } finally {
      _answered = false;
    }
  }
}

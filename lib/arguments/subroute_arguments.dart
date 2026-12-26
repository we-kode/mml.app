import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Navigation arguments for subroutes.
class SubrouteArguments {
  /// Arguemnt which can be passed to the subroute.
  final dynamic arg;

  /// Returns the title of the subroute in the current language; the subroute
  /// keeps the title of the page it was opened from, if not set.
  final String Function(AppLocalizations locales)? titleOf;

  /// Initializes the [SubrouteArguments].
  SubrouteArguments({this.arg, this.titleOf});
}

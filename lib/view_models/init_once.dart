import 'package:flutter/widgets.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Initializes a view model once per instance and keeps its [locales] in sync
/// with the localizations of its screen.
mixin InitOnce {
  Future<bool>? _init;

  /// Locales of the application.
  late AppLocalizations locales;

  /// Updates the [locales] from the [context] and returns the result of the
  /// first [initialize] call of this view model.
  Future<bool> initOnce(
    BuildContext context,
    Future<bool> Function() initialize,
  ) {
    locales = AppLocalizations.of(context)!;
    return _init ??= initialize();
  }
}

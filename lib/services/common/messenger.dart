import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Service that shows messages in the snackbar of the app.
class MessengerService {
  /// Instance of the messenger service.
  static final MessengerService _instance = MessengerService._();

  /// Global key to access the state of the snackbar.
  final GlobalKey<ScaffoldMessengerState> snackbarKey = GlobalKey();

  /// Private constructor of the service.
  MessengerService._();

  /// Returns the singleton instance of the [MessengerService].
  static MessengerService getInstance() {
    return _instance;
  }

  /// Shows the given [text] in the app snackbar, optionally with an
  /// [action].
  void showMessage(String text, {SnackBarAction? action}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final SnackBar snackBar = SnackBar(
        content: Text(text),
        action: action,
        duration: const Duration(seconds: 5),
      );
      snackbarKey.currentState?.showSnackBar(snackBar);
    });
  }

  AppLocalizations get _locales =>
      AppLocalizations.of(snackbarKey.currentContext!)!;

  /// Translated string for bad certificate errors.
  String get badCertificate => _locales.badCertificate;

  /// Translated string for a livestream, which can not be played, because it
  /// sends nothing.
  String get livestreamOffline => _locales.livestreamOfflineHint;

  /// Translated string for a message if a record is not found.
  String get notFound => _locales.notFound;

  /// Returns the translated string for unexpected errors with the passed
  /// [message].
  String unexpectedError(String message) => _locales.unexpectedError(message);

  /// Translated string for a share link of another server.
  String get shareLinkOtherServer => _locales.shareLinkOtherServer;

  /// Translated string for a selection with more records than fit into one
  /// share link.
  String shareTooMany(int limit) => _locales.shareTooMany(limit);

  /// Translated string for a search with too many filter values to be shared.
  String shareSearchTooLarge(int max) => _locales.shareSearchTooLarge(max);

  /// Translated string for forbidden errors.
  String get forbidden => _locales.forbidden;

  /// Translated string for automatic logout.
  String get reRegister => _locales.reRegister;

  /// Message, when an admin rejected the new registration.
  String get registrationRejected => _locales.registrationRejected;

  /// Translated string for server not reachable.
  String get notReachable => _locales.notReachable;

  /// Translated string for not available records.
  String get notReachableRecord => _locales.notReachableRecord;

  /// Translated string for file not found.
  String get fileNotFound => _locales.fileNotFound;

  /// Translated string for error on downloading.
  String get downloadError => _locales.downloadError;

  /// Returns the translated string for [failed] of [total] records, which could not be downloaded.
  String downloadPartlyFailed(int failed, int total) =>
      _locales.downloadPartlyFailed(failed, total);

  /// Translated string for error on downloading.
  String get notCompatibleFile => _locales.notCompatibleFile;

  /// Returns the translated string for files larger than [size] megabytes.
  String fileTooLarge(int size) => _locales.fileTooLarge(size);

  /// Translated string for a message if the cache is cleared successfully.
  String get cacheCleared => _locales.cacheCleared;

  /// Translated string for a message if the cache could not be cleared.
  String get cacheClearedFailed => _locales.cacheClearedFailed;

  /// Translated string for a message if a link could not be opened.
  String get linkNotOpened => _locales.linkNotOpened;
}

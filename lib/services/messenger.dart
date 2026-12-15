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

  /// Translated string for bad certificate errors.
  String get badCertificate {
    return AppLocalizations.of(snackbarKey.currentContext!)!.badCertificate;
  }

  /// Translated string for a livestream, which can not be played, because it
  /// sends nothing.
  String get livestreamOffline {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .livestreamOfflineHint;
  }

  /// Translated string for a message if a record is not found.
  String get notFound {
    return AppLocalizations.of(snackbarKey.currentContext!)!.notFound;
  }

  /// Returns the translated string for unexpected errors with the passed
  /// [message].
  String unexpectedError(String message) {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .unexpectedError(message);
  }

  /// Translated string for a share link of another server.
  String get shareLinkOtherServer {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .shareLinkOtherServer;
  }

  /// Translated string for a selection with more records than fit into one
  /// share link.
  String shareTooMany(int limit) {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .shareTooMany(limit);
  }

  /// Translated string for a search with too many filter values to be shared.
  String shareSearchTooLarge(int max) {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .shareSearchTooLarge(max);
  }

  /// Translated string for forbidden errors.
  String get forbidden {
    return AppLocalizations.of(snackbarKey.currentContext!)!.forbidden;
  }

  /// Translated string for automatic logout.
  String get reRegister {
    return AppLocalizations.of(snackbarKey.currentContext!)!.reRegister;
  }

  /// Translated string for server not reachable.
  String get notReachable {
    return AppLocalizations.of(snackbarKey.currentContext!)!.notReachable;
  }

  /// Translated string for not available records.
  String get notReachableRecord {
    return AppLocalizations.of(snackbarKey.currentContext!)!.notReachableRecord;
  }

  /// Translated string for file not found.
  String get fileNotFound {
    return AppLocalizations.of(snackbarKey.currentContext!)!.fileNotFound;
  }

  /// Translated string for error on downloading.
  String get downloadError {
    return AppLocalizations.of(snackbarKey.currentContext!)!.downloadError;
  }

  /// Returns the translated string for [failed] of [total] records, which could not be downloaded.
  String downloadPartlyFailed(int failed, int total) {
    return AppLocalizations.of(snackbarKey.currentContext!)!
        .downloadPartlyFailed(failed, total);
  }

  /// Translated string for error on downloading.
  String get notCompatibleFile {
    return AppLocalizations.of(snackbarKey.currentContext!)!.notCompatibleFile;
  }

  /// Returns the translated string for files larger than [size] megabytes.
  String fileTooLarge(int size) {
    return AppLocalizations.of(snackbarKey.currentContext!)!.fileTooLarge(size);
  }

  /// Translated string for a message if the cache is cleared successfully.
  String get cacheCleared {
    return AppLocalizations.of(snackbarKey.currentContext!)!.cacheCleared;
  }

  /// Translated string for a message if the cache could not be cleared.
  String get cacheClearedFailed {
    return AppLocalizations.of(snackbarKey.currentContext!)!.cacheClearedFailed;
  }

  /// Translated string for a message if a link could not be opened.
  String get linkNotOpened {
    return AppLocalizations.of(snackbarKey.currentContext!)!.linkNotOpened;
  }
}

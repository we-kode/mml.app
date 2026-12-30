import 'package:mml_app/services/common/messenger.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service that opens links outside of the app.
class LinkService {
  /// Instance of the service.
  static final LinkService _instance = LinkService._();

  final MessengerService _messenger = MessengerService.getInstance();

  LinkService._();

  /// Returns the singleton instance of the [LinkService].
  static LinkService getInstance() {
    return _instance;
  }

  /// Opens the page with the [url] in an in-app browser view.
  Future<void> openPage(String url) =>
      open(Uri.parse(url), LaunchMode.inAppBrowserView);

  /// Opens the [uri] and shows a message, if this is not possible.
  Future<void> open(
    Uri uri, [
    LaunchMode mode = LaunchMode.platformDefault,
  ]) async {
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: mode);
    } catch (_) {
      launched = false;
    }
    if (!launched) {
      _messenger.showMessage(_messenger.linkNotOpened);
    }
  }
}

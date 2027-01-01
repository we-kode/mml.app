import 'package:mml_app/services/common/links.dart';

/// View model of links to pages outside of the app. It keeps no state, so
/// widgets create it, whenever they need it.
class LinksViewModel {
  /// Opens the page with the [url] and shows a message, if this is not
  /// possible.
  Future<void> openPage(String url) => LinkService.getInstance().openPage(url);
}

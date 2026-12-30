import 'package:flutter/foundation.dart';
import 'package:mml_app/models/share/share_link_info.dart';
import 'package:mml_app/services/share/share.dart';

/// View model of the page with the active share links of the user.
class ShareLinksViewModel extends ChangeNotifier {
  final ShareService _service;
  bool _disposed = false;

  /// The active links.
  List<ShareLinkInfo> links = [];

  /// Initializes the view model. Another [service] can be passed for tests.
  ShareLinksViewModel({ShareService? service})
    : _service = service ?? ShareService.getInstance();

  /// Loads the links.
  Future<List<ShareLinkInfo>> load() async => links = await _service.getLinks();

  /// Deletes the [link] and remembers, whether links are left, also when the
  /// page was closed meanwhile.
  Future<void> delete(ShareLinkInfo link) async {
    try {
      await _service.deleteLink(link.id);
      links.remove(link);
      if (!_disposed) {
        notifyListeners();
      }
      await _service.rememberLinks(links.isNotEmpty);
    } catch (_) {
      // Errors are shown by the api service.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/announcements/announcement.dart';
import 'package:mml_app/services/announcements/announcements.dart';
import 'package:mml_app/services/common/messenger.dart';

/// View model of the banner with the announcements.
class AnnouncementBannerViewModel {
  final AnnouncementService _service = AnnouncementService.getInstance();

  /// The shown announcements, notifies about changes.
  ValueNotifier<List<Announcement>> get visible => _service.visible;

  /// Hides the [announcement] and offers to show it again.
  Future<void> dismiss(
    Announcement announcement,
    AppLocalizations locales,
  ) async {
    await _service.dismiss(announcement);
    MessengerService.getInstance().showMessage(
      locales.announcementHidden,
      action: SnackBarAction(
        label: locales.undo,
        onPressed: () => _service.restore(announcement),
      ),
    );
  }
}

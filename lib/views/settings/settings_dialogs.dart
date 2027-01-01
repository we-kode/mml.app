import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/dialogs/announcement_sheet.dart';
import 'package:mml_app/components/dialogs/delete_dialog.dart';
import 'package:mml_app/view_models/settings/settings.dart';

/// Dialogs of the settings, which pass the choice of the user to the
/// [SettingsViewModel].
abstract final class SettingsDialogs {
  /// Shows all active announcements including the dismissed ones.
  static Future<void> announcements(
    BuildContext context,
    SettingsViewModel vm,
  ) async {
    final announcements = await vm.announcements();
    if (context.mounted) {
      await AnnouncementSheet.show(context, announcements);
    }
  }

  /// Clears the cache after the user confirmed it.
  static Future<void> clearCache(
    BuildContext context,
    SettingsViewModel vm,
  ) async {
    if (await showDeleteDialog(
      context,
      message: vm.locales.cacheRemoveConfirmation,
    )) {
      await vm.cache.clear();
    }
  }

  /// Removes the registration after the user confirmed it.
  static Future<void> removeRegistration(
    BuildContext context,
    SettingsViewModel vm,
  ) async {
    if (await showDeleteDialog(
      context,
      message: vm.locales.removeRegistrationConfirmation,
    )) {
      await vm.removeRegistration();
    }
  }
}

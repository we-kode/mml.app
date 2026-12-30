import 'package:mml_app/arguments/subroute_arguments.dart';
import 'package:mml_app/constants/app_config.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/common/links.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/view_models/client/server_connection.dart';
import 'package:mml_app/view_models/settings/client_data.dart';
import 'package:mml_app/view_models/settings/faq.dart';
import 'package:mml_app/view_models/settings/licenses_overview.dart';
import 'package:mml_app/view_models/settings/settings.dart';

/// Pages inside and outside of the app, which the settings lead to.
class SettingsNavigation {
  void _open(String route, String Function(AppLocalizations locales) titleOf) =>
      RouterService.getInstance().pushNestedRoute(
        route,
        arguments: SubrouteArguments(titleOf: titleOf),
      );

  /// Redirects to the connection update screen.
  void openServerConnection() => _open(
    ServerConnectionViewModel.route,
    (locales) => locales.settingsSectionConnection,
  );

  /// Redirects to the license overview screen.
  void showLicensesOverview() =>
      _open(LicensesOverviewViewModel.route, (locales) => locales.licenses);

  /// Opens the legal information in an in-app browser view.
  Future<void> showLegalInformation() =>
      LinkService.getInstance().openPage(AppConfig.legalInfoUrl);

  /// Opens the privacy policy in an in-app browser view.
  Future<void> showPrivacyPolicy() =>
      LinkService.getInstance().openPage(AppConfig.privacyUrl);

  /// Redirects to the screen with the data the server stores about the client.
  void showClientData() =>
      _open(ClientDataViewModel.route, (locales) => locales.clientData);

  /// Redirects to the page with the options of the share links of the user.
  void showShareSettings() => _open(
    SettingsViewModel.shareSettingsRoute,
    (locales) => locales.shareSettings,
  );

  /// Redirects to the page with the active download links of the user.
  void showShareLinks() => _open(
    SettingsViewModel.shareLinksRoute,
    (locales) => locales.shareMyLinks,
  );

  /// Redirects to the faq screen.
  void showFAQ() => _open(FAQViewModel.route, (locales) => locales.faq);

  /// Opens the mail program to send feedback with the name of the app as
  /// [subject].
  Future<void> sendFeedback(String subject) async {
    if (AppConfig.supportEMail.isEmpty) {
      return;
    }

    await LinkService.getInstance().open(
      Uri(
        scheme: 'mailto',
        path: AppConfig.supportEMail,
        query: 'subject=${Uri.encodeComponent(subject)}',
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// FAQ detail screen.
class FAQScreen extends StatelessWidget {
  /// Initializes the instance.
  const FAQScreen({super.key});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            ExpansionTile(
              title: Text(locales.faqAddFavorites),
              children: [
                ListTile(title: Text(locales.faqAddFavoritesDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqRemoveFavorites),
              children: [
                ListTile(title: Text(locales.faqRemoveFavoritesDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqShareLinks),
              children: [
                ListTile(title: Text(locales.faqShareLinksDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqShareDownload),
              children: [
                ListTile(title: Text(locales.faqShareDownloadDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqShareFavorites),
              children: [
                ListTile(title: Text(locales.faqShareFavoritesDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqFavoriteBackup),
              children: [
                ListTile(title: Text(locales.faqFavoriteBackupDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqResumePlayback),
              children: [
                ListTile(title: Text(locales.faqResumePlaybackDescription)),
              ],
            ),
            ExpansionTile(
              title: Text(locales.faqLivestreamNetwork),
              children: [
                ListTile(title: Text(locales.livestreamUnreachableHint)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';

/// Screen with the frequently asked questions. A question opens its answer.
class FAQScreen extends StatelessWidget {
  /// Initializes the screen.
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locales = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entries = [
      (locales.faqAddFavorites, locales.faqAddFavoritesDescription),
      (locales.faqRemoveFavorites, locales.faqRemoveFavoritesDescription),
      (locales.faqShareLinks, locales.faqShareLinksDescription),
      (locales.faqShareDownload, locales.faqShareDownloadDescription),
      (locales.faqShareFavorites, locales.faqShareFavoritesDescription),
      (locales.faqFavoriteBackup, locales.faqFavoriteBackupDescription),
      (locales.faqResumePlayback, locales.faqResumePlaybackDescription),
      (locales.faqLivestreamNetwork, locales.livestreamUnreachableHint),
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: WkdSpace.s2),
      children: [
        for (final (question, answer) in entries)
          ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(question, style: theme.textTheme.titleMedium),
            childrenPadding: const EdgeInsets.fromLTRB(
              WkdSpace.s4,
              0,
              WkdSpace.s4,
              WkdSpace.s4,
            ),
            expandedAlignment: AlignmentDirectional.centerStart,
            children: [
              Text(
                answer,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

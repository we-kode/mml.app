import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/types/records/record_grouping.dart';

/// Name of a [RecordGrouping] in the settings.
extension RecordGroupingDisplay on RecordGrouping {
  /// Returns the translated name of the grouping.
  String label(AppLocalizations locales) => switch (this) {
    RecordGrouping.dateAndAlbum => locales.groupingDateAlbum,
    RecordGrouping.date => locales.groupingDate,
    RecordGrouping.month => locales.groupingMonth,
    RecordGrouping.year => locales.groupingYear,
    RecordGrouping.album => locales.groupingAlbum,
    RecordGrouping.artist => locales.groupingArtist,
    RecordGrouping.genre => locales.groupingGenre,
    RecordGrouping.language => locales.groupingLanguage,
    RecordGrouping.none => locales.groupingNone,
  };
}

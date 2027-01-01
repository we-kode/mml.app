import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mml_app/components/lists/shimmer_cover.dart';
import 'package:mml_app/extensions/common/datetime.dart';
import 'package:mml_app/extensions/common/duration_double.dart';
import 'package:mml_app/extensions/common/flag.dart';
import 'package:mml_app/manager/image_cache_manager.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/records/record_language.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record_view_settings.dart';
import 'package:mml_app/models/common/subfilter.dart';
import 'package:mml_app/types/records/record_grouping.dart';

part 'record.g.dart';

/// Record model that holds all information of a record.
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class Record extends ModelBase {
  /// Id of the client.
  final String? recordId;

  /// Title of the record.
  String? title;

  /// Track number of the record.
  int? trackNumber;

  /// The date the record was created..
  DateTime? date;

  /// The duration of the record in milliseconds.
  double? duration;

  /// The artists or null if no one provided.
  String? artist;

  /// Id of the artist or null if no one provided or the server does not send
  /// it.
  @JsonKey(includeToJson: false)
  String? artistId;

  /// Genre of the record or null if no one provided.
  String? genre;

  /// Id of the genre or null if no one provided or the server does not send
  /// it.
  @JsonKey(includeToJson: false)
  String? genreId;

  /// Album of the record or null if no one provided.
  String? album;

  /// Id of the album or null if no one provided or the server does not send it.
  @JsonKey(includeToJson: false)
  String? albumId;

  /// Language of the record or null if no one provided.
  String? language;

  /// Id of the language or null if no one provided or the server does not
  /// send it.
  @JsonKey(includeToJson: false)
  String? languageId;

  /// Group of the record, formatted once since lists read it for every tile.
  String? _group;

  /// Checksum of the record data.
  String? checksum;

  /// The cover image of the record.
  String? cover;

  /// Whether the server has a transcript of the record. Servers without AI
  /// processing do not send it.
  @JsonKey(includeToJson: false, defaultValue: false)
  bool hasTranscript;

  RecordViewSettings? _viewSettings;

  /// Creates a new record instance with the given values.
  Record({
    required this.recordId,
    required this.checksum,
    this.title,
    this.trackNumber,
    this.date,
    this.duration = 0,
    this.album,
    this.albumId,
    this.artist,
    this.genre,
    this.language,
    this.cover,
    this.hasTranscript = false,
    super.isDeletable,
  });

  /// Converts a json object/map to the record model.
  factory Record.fromJson(Map<String, dynamic> json) => _$RecordFromJson(json);

  set viewSettings(RecordViewSettings viewSettings) {
    _viewSettings = viewSettings;
  }

  /// Converts the current record model to a json object/map.
  Map<String, dynamic> toJson() => _$RecordToJson(this);

  @override
  String getDisplayDescription() {
    final tn =
        _viewSettings != null &&
            _viewSettings!.tracknumber &&
            trackNumber != null
        ? '$trackNumber - '
        : '';
    return "$tn$title";
  }

  @override
  dynamic getIdentifier() {
    return recordId;
  }

  @override
  String? getSubtitle(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return artist ?? locales.unknown;
  }

  @override
  String? getMetadata(BuildContext context) {
    return duration?.asFormattedDuration();
  }

  @override
  String? getSubMetadata(BuildContext context) =>
      getSubMetadataSpan(context)?.toPlainText();

  @override
  TextSpan? getSubMetadataSpan(BuildContext context) {
    if (_viewSettings == null) {
      return null;
    }

    final hasLanguage =
        _viewSettings!.language && (language?.isNotEmpty ?? false);
    return TextSpan(
      children: [
        if (_viewSettings!.genre && genre != null) TextSpan(text: genre),
        if (hasLanguage) ...[
          const TextSpan(text: ' '),
          language.asFlagSpan(context),
        ],
      ],
    );
  }

  @override
  String? getAvatarString() {
    return cover;
  }

  @override
  Widget? getAvatar(BuildContext? context) {
    if (_viewSettings == null || !_viewSettings!.cover) {
      return null;
    }

    return getCover() ?? const Icon(Symbols.music_note);
  }

  /// Returns the cover of the record or null, if it has none. Unlike
  /// [getAvatar] it does not depend on the settings of the list, so the
  /// player and the playlists always show the cover.
  Widget? getCover() {
    if (cover == null || cover!.isEmpty) {
      return null;
    }

    return CachedNetworkImage(
      cacheKey: cover,
      imageUrl: cover!,
      placeholder: (context, url) => const ShimmerCover(),
      errorWidget: (context, url, error) => const Icon(Symbols.music_note_2),
      cacheManager: ImageCacheManager(),
    );
  }

  @override
  String? getGroup(BuildContext context) {
    return _group ??= _formatGroup();
  }

  String _formatGroup() {
    final (day, album) = getDateAndAlbumLines();
    return album == null ? day : '$day: $album';
  }

  /// Returns the lines of the header of the date and album group: the day
  /// with its weekday and the album below, or the album first, if
  /// [albumFirst] is set. Without an album only the day is shown.
  (String, String?) getDateAndAlbumLines({bool albumFirst = false}) {
    final day = date ?? DateTime.now();
    final dayLine = '${DateFormat.yMd().format(day)} - ${day.weekdayName()}';
    if (album?.isEmpty ?? true) {
      return (dayLine, null);
    }

    return albumFirst ? (album!, dayLine) : (dayLine, album);
  }

  /// Returns the month of the record as group.
  String? getMonthGroup() =>
      date == null ? null : DateFormat.yMMMM().format(date!);

  /// Returns the year of the record as group.
  String? getYearGroup() => date == null ? null : DateFormat.y().format(date!);

  /// Returns the day of the record with its weekday as group.
  String? getDateGroup() => date == null
      ? null
      : '${DateFormat.yMd().format(date!)} - ${date!.weekdayName()}';

  /// Returns the group of the record in the [grouping], with the [locales]
  /// naming records without the tag.
  String? getGroupOf(RecordGrouping grouping, AppLocalizations locales) {
    String name(String? value, String fallback) =>
        value?.trim().isNotEmpty ?? false ? value! : fallback;
    return switch (grouping) {
      RecordGrouping.dateAndAlbum => _group ??= _formatGroup(),
      RecordGrouping.date => getDateGroup(),
      RecordGrouping.month => getMonthGroup(),
      RecordGrouping.year => getYearGroup(),
      RecordGrouping.album => name(album, locales.withoutAlbum),
      RecordGrouping.artist => name(artist, locales.withoutArtist),
      RecordGrouping.genre => name(genre, locales.withoutGenre),
      RecordGrouping.language => name(
        RecordLanguage.namesOf(language, locales.localeName),
        locales.withoutLanguage,
      ),
      RecordGrouping.none => null,
    };
  }

  /// Returns the filter matching the group of the record in the [grouping]
  /// or null, if the group cannot be filtered.
  Subfilter? getGroupFilterOf(RecordGrouping grouping) {
    List<String>? ids(String? id) => id == null ? null : [id];
    return switch (grouping) {
      RecordGrouping.dateAndAlbum => getGroupFilter(),
      RecordGrouping.date when date != null => ID3TagFilter(
        startDate: DateTime.utc(date!.year, date!.month, date!.day),
        endDate: DateTime.utc(date!.year, date!.month, date!.day),
      ),
      RecordGrouping.month when date != null => ID3TagFilter(
        startDate: DateTime.utc(date!.year, date!.month),
        endDate: DateTime.utc(date!.year, date!.month + 1, 0),
      ),
      RecordGrouping.year when date != null => ID3TagFilter(
        startDate: DateTime.utc(date!.year),
        endDate: DateTime.utc(date!.year, 12, 31),
      ),
      RecordGrouping.language when languageId != null => ID3TagFilter(
        languages: ids(languageId),
      ),
      RecordGrouping.album when albumId != null => ID3TagFilter(
        albums: ids(albumId),
      ),
      RecordGrouping.artist when artistId != null => ID3TagFilter(
        artists: ids(artistId),
      ),
      RecordGrouping.genre when genreId != null => ID3TagFilter(
        genres: ids(genreId),
      ),
      _ => null,
    };
  }

  @override
  Subfilter? getGroupFilter() {
    final hasAlbum = album?.isNotEmpty ?? false;
    if (date == null || (hasAlbum && albumId == null)) {
      return null;
    }

    final day = DateTime.utc(date!.year, date!.month, date!.day);
    return ID3TagFilter(
      albums: hasAlbum ? [albumId!] : null,
      startDate: day,
      endDate: day,
    );
  }
}

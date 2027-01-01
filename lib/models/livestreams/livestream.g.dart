// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Livestream _$LivestreamFromJson(Map<String, dynamic> json) =>
    Livestream(
        recordId: json['recordId'] as String?,
        title: json['title'] as String?,
        state: json['state'] == null
            ? LivestreamState.online
            : LivestreamState.fromValue((json['state'] as num?)?.toInt()),
        kind: (json['kind'] as num?)?.toInt(),
      )
      ..isDeletable = json['isDeletable'] as bool?
      ..isSelectable = json['isSelectable'] as bool?
      ..trackNumber = (json['trackNumber'] as num?)?.toInt()
      ..date = json['date'] == null
          ? null
          : DateTime.parse(json['date'] as String)
      ..duration = (json['duration'] as num?)?.toDouble()
      ..artist = json['artist'] as String?
      ..artistId = json['artistId'] as String?
      ..genre = json['genre'] as String?
      ..genreId = json['genreId'] as String?
      ..album = json['album'] as String?
      ..albumId = json['albumId'] as String?
      ..language = json['language'] as String?
      ..languageId = json['languageId'] as String?
      ..checksum = json['checksum'] as String?
      ..cover = json['cover'] as String?
      ..hasTranscript = json['hasTranscript'] as bool? ?? false;

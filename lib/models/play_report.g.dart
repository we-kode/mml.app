// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$PlayReportToJson(PlayReport instance) =>
    <String, dynamic>{
      'recordId': ?instance.recordId,
      'livestreamId': ?instance.livestreamId,
      'startedAt': PlayReport._toUtc(instance.startedAt),
      'listenedSeconds': instance.listenedSeconds,
      'completed': instance.completed,
      'skipped': instance.skipped,
    };

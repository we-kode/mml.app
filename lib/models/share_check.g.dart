// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_check.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareCheck _$ShareCheckFromJson(Map<String, dynamic> json) => ShareCheck(
  shareable: (json['shareable'] as num?)?.toInt() ?? 0,
  total: (json['total'] as num?)?.toInt() ?? 0,
  limit: (json['limit'] as num?)?.toInt() ?? 200,
  shareableRecords:
      (json['shareableRecords'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);

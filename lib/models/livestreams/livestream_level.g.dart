// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'livestream_level.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LivestreamLevel _$LivestreamLevelFromJson(Map<String, dynamic> json) =>
    LivestreamLevel(
      level: (json['level'] as num?)?.toDouble() ?? 0.0,
      bands:
          (json['bands'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
    );

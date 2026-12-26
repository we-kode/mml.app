// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_link_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareLinkInfo _$ShareLinkInfoFromJson(Map<String, dynamic> json) =>
    ShareLinkInfo(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      singleUse: json['singleUse'] as bool,
      allowListening: json['allowListening'] as bool? ?? false,
      recordCount: (json['recordCount'] as num).toInt(),
    );

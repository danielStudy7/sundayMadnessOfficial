// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'league_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeagueMember _$LeagueMemberFromJson(Map<String, dynamic> json) =>
    _LeagueMember(
      league_id: json['league_id'] as String,
      manager_id: json['manager_id'] as String,
      role: json['role'] as String,
      joined_at: json['joined_at'] == null
          ? null
          : DateTime.parse(json['joined_at'] as String),
    );

Map<String, dynamic> _$LeagueMemberToJson(_LeagueMember instance) =>
    <String, dynamic>{
      'league_id': instance.league_id,
      'manager_id': instance.manager_id,
      'role': instance.role,
      'joined_at': instance.joined_at?.toIso8601String(),
    };

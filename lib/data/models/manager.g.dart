// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manager.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Manager _$ManagerFromJson(Map<String, dynamic> json) => _Manager(
  id: json['id'] as String,
  user_id: json['user_id'] as String?,
  display_name: json['display_name'] as String,
  full_name: json['full_name'] as String?,
  avatar_url: json['avatar_url'] as String?,
  is_active: json['is_active'] as bool? ?? true,
  status: json['status'] as String? ?? 'active',
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ManagerToJson(_Manager instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.user_id,
  'display_name': instance.display_name,
  'full_name': instance.full_name,
  'avatar_url': instance.avatar_url,
  'is_active': instance.is_active,
  'status': instance.status,
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};

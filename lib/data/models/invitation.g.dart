// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Invitation _$InvitationFromJson(Map<String, dynamic> json) => _Invitation(
  id: json['id'] as String,
  league_id: json['league_id'] as String,
  email: json['email'] as String?,
  token: json['token'] as String,
  role: json['role'] as String,
  status: json['status'] as String,
  invited_by: json['invited_by'] as String?,
  expires_at: json['expires_at'] == null
      ? null
      : DateTime.parse(json['expires_at'] as String),
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$InvitationToJson(_Invitation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'league_id': instance.league_id,
      'email': instance.email,
      'token': instance.token,
      'role': instance.role,
      'status': instance.status,
      'invited_by': instance.invited_by,
      'expires_at': instance.expires_at?.toIso8601String(),
      'created_at': instance.created_at?.toIso8601String(),
    };

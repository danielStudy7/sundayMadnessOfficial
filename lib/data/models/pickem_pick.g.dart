// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickem_pick.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PickemPick _$PickemPickFromJson(Map<String, dynamic> json) => _PickemPick(
  id: json['id'] as String,
  matchup_id: json['matchup_id'] as String,
  manager_id: json['manager_id'] as String,
  predicted_winner_id: json['predicted_winner_id'] as String,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PickemPickToJson(_PickemPick instance) =>
    <String, dynamic>{
      'id': instance.id,
      'matchup_id': instance.matchup_id,
      'manager_id': instance.manager_id,
      'predicted_winner_id': instance.predicted_winner_id,
      'created_at': instance.created_at?.toIso8601String(),
      'updated_at': instance.updated_at?.toIso8601String(),
    };

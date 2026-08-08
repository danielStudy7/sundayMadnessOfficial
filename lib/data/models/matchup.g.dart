// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matchup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Matchup _$MatchupFromJson(Map<String, dynamic> json) => _Matchup(
  id: json['id'] as String,
  season_id: json['season_id'] as String,
  week: const NumIntConverter().fromJson(json['week']),
  is_playoff: json['is_playoff'] as bool? ?? false,
  is_consolation: json['is_consolation'] as bool? ?? false,
  is_final: json['is_final'] as bool? ?? true,
  home_manager_id: json['home_manager_id'] as String,
  away_manager_id: json['away_manager_id'] as String,
  home_points: const NumDoubleConverter().fromJson(json['home_points']),
  away_points: const NumDoubleConverter().fromJson(json['away_points']),
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$MatchupToJson(_Matchup instance) => <String, dynamic>{
  'id': instance.id,
  'season_id': instance.season_id,
  'week': const NumIntConverter().toJson(instance.week),
  'is_playoff': instance.is_playoff,
  'is_consolation': instance.is_consolation,
  'is_final': instance.is_final,
  'home_manager_id': instance.home_manager_id,
  'away_manager_id': instance.away_manager_id,
  'home_points': const NumDoubleConverter().toJson(instance.home_points),
  'away_points': const NumDoubleConverter().toJson(instance.away_points),
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};

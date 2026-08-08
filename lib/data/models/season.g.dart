// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Season _$SeasonFromJson(Map<String, dynamic> json) => _Season(
  id: json['id'] as String,
  league_id: json['league_id'] as String,
  year: const NumIntConverter().fromJson(json['year']),
  regular_season_games: const NumIntNullableConverter().fromJson(
    json['regular_season_games'],
  ),
  num_teams: const NumIntNullableConverter().fromJson(json['num_teams']),
  is_complete: json['is_complete'] as bool? ?? false,
  champion_id: json['champion_id'] as String?,
  runner_up_id: json['runner_up_id'] as String?,
  toilet_bowl_id: json['toilet_bowl_id'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SeasonToJson(_Season instance) => <String, dynamic>{
  'id': instance.id,
  'league_id': instance.league_id,
  'year': const NumIntConverter().toJson(instance.year),
  'regular_season_games': const NumIntNullableConverter().toJson(
    instance.regular_season_games,
  ),
  'num_teams': const NumIntNullableConverter().toJson(instance.num_teams),
  'is_complete': instance.is_complete,
  'champion_id': instance.champion_id,
  'runner_up_id': instance.runner_up_id,
  'toilet_bowl_id': instance.toilet_bowl_id,
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};

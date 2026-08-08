// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SeasonEntry _$SeasonEntryFromJson(Map<String, dynamic> json) => _SeasonEntry(
  id: json['id'] as String,
  season_id: json['season_id'] as String,
  manager_id: json['manager_id'] as String,
  points_for: json['points_for'] == null
      ? 0
      : const NumDoubleConverter().fromJson(json['points_for']),
  points_against: json['points_against'] == null
      ? 0
      : const NumDoubleConverter().fromJson(json['points_against']),
  wins: json['wins'] == null
      ? 0
      : const NumIntConverter().fromJson(json['wins']),
  losses: json['losses'] == null
      ? 0
      : const NumIntConverter().fromJson(json['losses']),
  ties: json['ties'] == null
      ? 0
      : const NumIntConverter().fromJson(json['ties']),
  regular_season_rank: const NumIntNullableConverter().fromJson(
    json['regular_season_rank'],
  ),
  final_rank: const NumIntNullableConverter().fromJson(json['final_rank']),
  made_playoffs: json['made_playoffs'] as bool? ?? false,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$SeasonEntryToJson(
  _SeasonEntry instance,
) => <String, dynamic>{
  'id': instance.id,
  'season_id': instance.season_id,
  'manager_id': instance.manager_id,
  'points_for': const NumDoubleConverter().toJson(instance.points_for),
  'points_against': const NumDoubleConverter().toJson(instance.points_against),
  'wins': const NumIntConverter().toJson(instance.wins),
  'losses': const NumIntConverter().toJson(instance.losses),
  'ties': const NumIntConverter().toJson(instance.ties),
  'regular_season_rank': const NumIntNullableConverter().toJson(
    instance.regular_season_rank,
  ),
  'final_rank': const NumIntNullableConverter().toJson(instance.final_rank),
  'made_playoffs': instance.made_playoffs,
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};

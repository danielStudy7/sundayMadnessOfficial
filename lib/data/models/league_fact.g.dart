// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'league_fact.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeagueFact _$LeagueFactFromJson(Map<String, dynamic> json) => _LeagueFact(
  league_id: json['league_id'] as String,
  category: json['category'] as String,
  manager_id: json['manager_id'] as String?,
  year: const NumIntNullableConverter().fromJson(json['year']),
  fact: json['fact'] as String,
);

Map<String, dynamic> _$LeagueFactToJson(_LeagueFact instance) =>
    <String, dynamic>{
      'league_id': instance.league_id,
      'category': instance.category,
      'manager_id': instance.manager_id,
      'year': const NumIntNullableConverter().toJson(instance.year),
      'fact': instance.fact,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_matchup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenMatchup _$OpenMatchupFromJson(Map<String, dynamic> json) => _OpenMatchup(
  matchup_id: json['matchup_id'] as String,
  season_id: json['season_id'] as String,
  league_id: json['league_id'] as String,
  year: const NumIntConverter().fromJson(json['year']),
  week: const NumIntConverter().fromJson(json['week']),
  home_manager_id: json['home_manager_id'] as String,
  home_name: json['home_name'] as String,
  away_manager_id: json['away_manager_id'] as String,
  away_name: json['away_name'] as String,
  has_picked: json['has_picked'] as bool? ?? false,
  my_pick: json['my_pick'] as String?,
);

Map<String, dynamic> _$OpenMatchupToJson(_OpenMatchup instance) =>
    <String, dynamic>{
      'matchup_id': instance.matchup_id,
      'season_id': instance.season_id,
      'league_id': instance.league_id,
      'year': const NumIntConverter().toJson(instance.year),
      'week': const NumIntConverter().toJson(instance.week),
      'home_manager_id': instance.home_manager_id,
      'home_name': instance.home_name,
      'away_manager_id': instance.away_manager_id,
      'away_name': instance.away_name,
      'has_picked': instance.has_picked,
      'my_pick': instance.my_pick,
    };

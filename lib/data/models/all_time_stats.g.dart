// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_time_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AllTimeStats _$AllTimeStatsFromJson(Map<String, dynamic> json) =>
    _AllTimeStats(
      manager_id: json['manager_id'] as String,
      display_name: json['display_name'] as String,
      seasons: const NumIntConverter().fromJson(json['seasons']),
      total_pf: const NumDoubleConverter().fromJson(json['total_pf']),
      total_pa: const NumDoubleConverter().fromJson(json['total_pa']),
      wins: const NumIntConverter().fromJson(json['wins']),
      losses: const NumIntConverter().fromJson(json['losses']),
      ties: const NumIntConverter().fromJson(json['ties']),
      games: const NumIntConverter().fromJson(json['games']),
      ppg: const NumDoubleNullableConverter().fromJson(json['ppg']),
      papg: const NumDoubleNullableConverter().fromJson(json['papg']),
      win_pct: const NumDoubleNullableConverter().fromJson(json['win_pct']),
      playoff_appearances: const NumIntConverter().fromJson(
        json['playoff_appearances'],
      ),
    );

Map<String, dynamic> _$AllTimeStatsToJson(_AllTimeStats instance) =>
    <String, dynamic>{
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'seasons': const NumIntConverter().toJson(instance.seasons),
      'total_pf': const NumDoubleConverter().toJson(instance.total_pf),
      'total_pa': const NumDoubleConverter().toJson(instance.total_pa),
      'wins': const NumIntConverter().toJson(instance.wins),
      'losses': const NumIntConverter().toJson(instance.losses),
      'ties': const NumIntConverter().toJson(instance.ties),
      'games': const NumIntConverter().toJson(instance.games),
      'ppg': const NumDoubleNullableConverter().toJson(instance.ppg),
      'papg': const NumDoubleNullableConverter().toJson(instance.papg),
      'win_pct': const NumDoubleNullableConverter().toJson(instance.win_pct),
      'playoff_appearances': const NumIntConverter().toJson(
        instance.playoff_appearances,
      ),
    };

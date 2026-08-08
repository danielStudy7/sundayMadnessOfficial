// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rivalry_banner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RivalryBanner _$RivalryBannerFromJson(Map<String, dynamic> json) =>
    _RivalryBanner(
      matchup_id: json['matchup_id'] as String,
      season_id: json['season_id'] as String,
      league_id: json['league_id'] as String,
      week: const NumIntConverter().fromJson(json['week']),
      manager_id: json['manager_id'] as String,
      opponent_id: json['opponent_id'] as String,
      manager_name: json['manager_name'] as String,
      opponent_name: json['opponent_name'] as String,
      h2h_games: const NumIntConverter().fromJson(json['h2h_games']),
      h2h_wins: const NumIntConverter().fromJson(json['h2h_wins']),
      h2h_losses: const NumIntConverter().fromJson(json['h2h_losses']),
      h2h_ties: const NumIntConverter().fromJson(json['h2h_ties']),
      avg_pf: const NumDoubleNullableConverter().fromJson(json['avg_pf']),
      avg_pa: const NumDoubleNullableConverter().fromJson(json['avg_pa']),
      last_meeting_week: const NumIntNullableConverter().fromJson(
        json['last_meeting_week'],
      ),
      last_meeting_year: const NumIntNullableConverter().fromJson(
        json['last_meeting_year'],
      ),
      last_pf: const NumDoubleNullableConverter().fromJson(json['last_pf']),
      last_pa: const NumDoubleNullableConverter().fromJson(json['last_pa']),
    );

Map<String, dynamic> _$RivalryBannerToJson(_RivalryBanner instance) =>
    <String, dynamic>{
      'matchup_id': instance.matchup_id,
      'season_id': instance.season_id,
      'league_id': instance.league_id,
      'week': const NumIntConverter().toJson(instance.week),
      'manager_id': instance.manager_id,
      'opponent_id': instance.opponent_id,
      'manager_name': instance.manager_name,
      'opponent_name': instance.opponent_name,
      'h2h_games': const NumIntConverter().toJson(instance.h2h_games),
      'h2h_wins': const NumIntConverter().toJson(instance.h2h_wins),
      'h2h_losses': const NumIntConverter().toJson(instance.h2h_losses),
      'h2h_ties': const NumIntConverter().toJson(instance.h2h_ties),
      'avg_pf': const NumDoubleNullableConverter().toJson(instance.avg_pf),
      'avg_pa': const NumDoubleNullableConverter().toJson(instance.avg_pa),
      'last_meeting_week': const NumIntNullableConverter().toJson(
        instance.last_meeting_week,
      ),
      'last_meeting_year': const NumIntNullableConverter().toJson(
        instance.last_meeting_year,
      ),
      'last_pf': const NumDoubleNullableConverter().toJson(instance.last_pf),
      'last_pa': const NumDoubleNullableConverter().toJson(instance.last_pa),
    };

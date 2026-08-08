// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'what_if_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WhatIfSchedule _$WhatIfScheduleFromJson(Map<String, dynamic> json) =>
    _WhatIfSchedule(
      season_id: json['season_id'] as String,
      manager_id: json['manager_id'] as String,
      schedule_of: json['schedule_of'] as String,
      games: const NumIntConverter().fromJson(json['games']),
      wins: const NumIntConverter().fromJson(json['wins']),
      losses: const NumIntConverter().fromJson(json['losses']),
      ties: const NumIntConverter().fromJson(json['ties']),
      win_pct: const NumDoubleNullableConverter().fromJson(json['win_pct']),
    );

Map<String, dynamic> _$WhatIfScheduleToJson(_WhatIfSchedule instance) =>
    <String, dynamic>{
      'season_id': instance.season_id,
      'manager_id': instance.manager_id,
      'schedule_of': instance.schedule_of,
      'games': const NumIntConverter().toJson(instance.games),
      'wins': const NumIntConverter().toJson(instance.wins),
      'losses': const NumIntConverter().toJson(instance.losses),
      'ties': const NumIntConverter().toJson(instance.ties),
      'win_pct': const NumDoubleNullableConverter().toJson(instance.win_pct),
    };

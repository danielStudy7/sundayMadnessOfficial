// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'what_if_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WhatIfSummary _$WhatIfSummaryFromJson(Map<String, dynamic> json) =>
    _WhatIfSummary(
      season_id: json['season_id'] as String,
      manager_id: json['manager_id'] as String,
      actual_wins: const NumIntConverter().fromJson(json['actual_wins']),
      actual_losses: const NumIntConverter().fromJson(json['actual_losses']),
      actual_ties: const NumIntConverter().fromJson(json['actual_ties']),
      best_case_wins: const NumIntConverter().fromJson(json['best_case_wins']),
      worst_case_wins: const NumIntConverter().fromJson(
        json['worst_case_wins'],
      ),
      avg_wins_all_schedules: const NumDoubleNullableConverter().fromJson(
        json['avg_wins_all_schedules'],
      ),
      wins_vs_average: const NumDoubleNullableConverter().fromJson(
        json['wins_vs_average'],
      ),
    );

Map<String, dynamic> _$WhatIfSummaryToJson(
  _WhatIfSummary instance,
) => <String, dynamic>{
  'season_id': instance.season_id,
  'manager_id': instance.manager_id,
  'actual_wins': const NumIntConverter().toJson(instance.actual_wins),
  'actual_losses': const NumIntConverter().toJson(instance.actual_losses),
  'actual_ties': const NumIntConverter().toJson(instance.actual_ties),
  'best_case_wins': const NumIntConverter().toJson(instance.best_case_wins),
  'worst_case_wins': const NumIntConverter().toJson(instance.worst_case_wins),
  'avg_wins_all_schedules': const NumDoubleNullableConverter().toJson(
    instance.avg_wins_all_schedules,
  ),
  'wins_vs_average': const NumDoubleNullableConverter().toJson(
    instance.wins_vs_average,
  ),
};

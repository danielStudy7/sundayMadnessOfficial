// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickem_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PickemResult _$PickemResultFromJson(Map<String, dynamic> json) =>
    _PickemResult(
      pick_id: json['pick_id'] as String,
      matchup_id: json['matchup_id'] as String,
      season_id: json['season_id'] as String,
      week: const NumIntConverter().fromJson(json['week']),
      manager_id: json['manager_id'] as String,
      predicted_winner_id: json['predicted_winner_id'] as String,
      actual_winner_id: json['actual_winner_id'] as String?,
      is_correct: json['is_correct'] as bool?,
    );

Map<String, dynamic> _$PickemResultToJson(_PickemResult instance) =>
    <String, dynamic>{
      'pick_id': instance.pick_id,
      'matchup_id': instance.matchup_id,
      'season_id': instance.season_id,
      'week': const NumIntConverter().toJson(instance.week),
      'manager_id': instance.manager_id,
      'predicted_winner_id': instance.predicted_winner_id,
      'actual_winner_id': instance.actual_winner_id,
      'is_correct': instance.is_correct,
    };

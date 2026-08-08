// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickem_standing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PickemStanding _$PickemStandingFromJson(Map<String, dynamic> json) =>
    _PickemStanding(
      season_id: json['season_id'] as String,
      manager_id: json['manager_id'] as String,
      display_name: json['display_name'] as String,
      picks_graded: const NumIntConverter().fromJson(json['picks_graded']),
      correct: const NumIntConverter().fromJson(json['correct']),
      accuracy_pct: const NumDoubleNullableConverter().fromJson(
        json['accuracy_pct'],
      ),
    );

Map<String, dynamic> _$PickemStandingToJson(_PickemStanding instance) =>
    <String, dynamic>{
      'season_id': instance.season_id,
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'picks_graded': const NumIntConverter().toJson(instance.picks_graded),
      'correct': const NumIntConverter().toJson(instance.correct),
      'accuracy_pct': const NumDoubleNullableConverter().toJson(
        instance.accuracy_pct,
      ),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_evaluation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeEvaluation _$TradeEvaluationFromJson(Map<String, dynamic> json) =>
    _TradeEvaluation(
      trade_id: json['trade_id'] as String,
      season_id: json['season_id'] as String,
      week: const NumIntNullableConverter().fromJson(json['week']),
      manager_id: json['manager_id'] as String,
      display_name: json['display_name'] as String,
      players_received: const NumIntConverter().fromJson(
        json['players_received'],
      ),
      points_received: const NumDoubleNullableConverter().fromJson(
        json['points_received'],
      ),
    );

Map<String, dynamic> _$TradeEvaluationToJson(
  _TradeEvaluation instance,
) => <String, dynamic>{
  'trade_id': instance.trade_id,
  'season_id': instance.season_id,
  'week': const NumIntNullableConverter().toJson(instance.week),
  'manager_id': instance.manager_id,
  'display_name': instance.display_name,
  'players_received': const NumIntConverter().toJson(instance.players_received),
  'points_received': const NumDoubleNullableConverter().toJson(
    instance.points_received,
  ),
};

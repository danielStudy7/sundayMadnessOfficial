// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_vote_breakdown.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeVoteBreakdown _$TradeVoteBreakdownFromJson(Map<String, dynamic> json) =>
    _TradeVoteBreakdown(
      trade_id: json['trade_id'] as String,
      winner_manager_id: json['winner_manager_id'] as String?,
      label: json['label'] as String,
      votes: const NumIntConverter().fromJson(json['votes']),
      pct: const NumDoubleConverter().fromJson(json['pct']),
    );

Map<String, dynamic> _$TradeVoteBreakdownToJson(_TradeVoteBreakdown instance) =>
    <String, dynamic>{
      'trade_id': instance.trade_id,
      'winner_manager_id': instance.winner_manager_id,
      'label': instance.label,
      'votes': const NumIntConverter().toJson(instance.votes),
      'pct': const NumDoubleConverter().toJson(instance.pct),
    };

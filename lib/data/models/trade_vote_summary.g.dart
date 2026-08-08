// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_vote_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeVoteSummary _$TradeVoteSummaryFromJson(Map<String, dynamic> json) =>
    _TradeVoteSummary(
      trade_id: json['trade_id'] as String,
      season_id: json['season_id'] as String,
      total_votes: const NumIntConverter().fromJson(json['total_votes']),
      votes_fair: const NumIntConverter().fromJson(json['votes_fair']),
      has_voted: json['has_voted'] as bool?,
    );

Map<String, dynamic> _$TradeVoteSummaryToJson(_TradeVoteSummary instance) =>
    <String, dynamic>{
      'trade_id': instance.trade_id,
      'season_id': instance.season_id,
      'total_votes': const NumIntConverter().toJson(instance.total_votes),
      'votes_fair': const NumIntConverter().toJson(instance.votes_fair),
      'has_voted': instance.has_voted,
    };

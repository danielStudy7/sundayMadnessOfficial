// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_vote.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeVote _$TradeVoteFromJson(Map<String, dynamic> json) => _TradeVote(
  id: json['id'] as String,
  trade_id: json['trade_id'] as String,
  voter_manager_id: json['voter_manager_id'] as String,
  winner_manager_id: json['winner_manager_id'] as String?,
  comment: json['comment'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$TradeVoteToJson(_TradeVote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trade_id': instance.trade_id,
      'voter_manager_id': instance.voter_manager_id,
      'winner_manager_id': instance.winner_manager_id,
      'comment': instance.comment,
      'created_at': instance.created_at?.toIso8601String(),
      'updated_at': instance.updated_at?.toIso8601String(),
    };

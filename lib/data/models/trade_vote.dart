// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'trade_vote.freezed.dart';
part 'trade_vote.g.dart';

@freezed
abstract class TradeVote with _$TradeVote {
  const factory TradeVote({
    required String id,
    required String trade_id,
    required String voter_manager_id,
    String? winner_manager_id,
    String? comment,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _TradeVote;

  factory TradeVote.fromJson(Map<String, dynamic> json) =>
      _$TradeVoteFromJson(json);
}

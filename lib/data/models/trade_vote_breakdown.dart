// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade_vote_breakdown.freezed.dart';
part 'trade_vote_breakdown.g.dart';

@freezed
abstract class TradeVoteBreakdown with _$TradeVoteBreakdown {
  const factory TradeVoteBreakdown({
    required String trade_id,
    String? winner_manager_id,
    required String label,
    @NumIntConverter() required int votes,
    @NumDoubleConverter() required double pct,
  }) = _TradeVoteBreakdown;

  factory TradeVoteBreakdown.fromJson(Map<String, dynamic> json) =>
      _$TradeVoteBreakdownFromJson(json);
}

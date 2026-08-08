// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade_vote_summary.freezed.dart';
part 'trade_vote_summary.g.dart';

@freezed
abstract class TradeVoteSummary with _$TradeVoteSummary {
  const factory TradeVoteSummary({
    required String trade_id,
    required String season_id,
    @NumIntConverter() required int total_votes,
    @NumIntConverter() required int votes_fair,
    bool? has_voted,
  }) = _TradeVoteSummary;

  factory TradeVoteSummary.fromJson(Map<String, dynamic> json) =>
      _$TradeVoteSummaryFromJson(json);
}

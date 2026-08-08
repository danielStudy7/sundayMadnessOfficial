// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'goat_ranking.freezed.dart';
part 'goat_ranking.g.dart';

@freezed
abstract class GoatRanking with _$GoatRanking {
  const factory GoatRanking({
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int championships,
    @NumDoubleNullableConverter() double? win_pct,
    @NumDoubleNullableConverter() double? ppg,
    @NumIntConverter() required int playoff_appearances,
    @NumDoubleConverter() required double goat_score,
  }) = _GoatRanking;

  factory GoatRanking.fromJson(Map<String, dynamic> json) =>
      _$GoatRankingFromJson(json);
}

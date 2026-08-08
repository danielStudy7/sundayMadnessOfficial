// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade_evaluation.freezed.dart';
part 'trade_evaluation.g.dart';

@freezed
abstract class TradeEvaluation with _$TradeEvaluation {
  const factory TradeEvaluation({
    required String trade_id,
    required String season_id,
    @NumIntNullableConverter() int? week,
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int players_received,
    @NumDoubleNullableConverter() double? points_received,
  }) = _TradeEvaluation;

  factory TradeEvaluation.fromJson(Map<String, dynamic> json) =>
      _$TradeEvaluationFromJson(json);
}

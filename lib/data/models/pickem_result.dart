// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'pickem_result.freezed.dart';
part 'pickem_result.g.dart';

@freezed
abstract class PickemResult with _$PickemResult {
  const factory PickemResult({
    required String pick_id,
    required String matchup_id,
    required String season_id,
    @NumIntConverter() required int week,
    required String manager_id,
    required String predicted_winner_id,
    String? actual_winner_id,
    bool? is_correct,
  }) = _PickemResult;

  factory PickemResult.fromJson(Map<String, dynamic> json) =>
      _$PickemResultFromJson(json);
}

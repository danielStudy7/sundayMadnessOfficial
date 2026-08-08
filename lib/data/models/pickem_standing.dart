// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'pickem_standing.freezed.dart';
part 'pickem_standing.g.dart';

@freezed
abstract class PickemStanding with _$PickemStanding {
  const factory PickemStanding({
    required String season_id,
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int picks_graded,
    @NumIntConverter() required int correct,
    @NumDoubleNullableConverter() double? accuracy_pct,
  }) = _PickemStanding;

  factory PickemStanding.fromJson(Map<String, dynamic> json) =>
      _$PickemStandingFromJson(json);
}

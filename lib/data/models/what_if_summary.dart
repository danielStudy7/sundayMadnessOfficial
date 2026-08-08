// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'what_if_summary.freezed.dart';
part 'what_if_summary.g.dart';

@freezed
abstract class WhatIfSummary with _$WhatIfSummary {
  const factory WhatIfSummary({
    required String season_id,
    required String manager_id,
    @NumIntConverter() required int actual_wins,
    @NumIntConverter() required int actual_losses,
    @NumIntConverter() required int actual_ties,
    @NumIntConverter() required int best_case_wins,
    @NumIntConverter() required int worst_case_wins,
    @NumDoubleNullableConverter() double? avg_wins_all_schedules,
    @NumDoubleNullableConverter() double? wins_vs_average,
  }) = _WhatIfSummary;

  factory WhatIfSummary.fromJson(Map<String, dynamic> json) =>
      _$WhatIfSummaryFromJson(json);
}

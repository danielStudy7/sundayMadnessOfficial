// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'all_time_stats.freezed.dart';
part 'all_time_stats.g.dart';

@freezed
abstract class AllTimeStats with _$AllTimeStats {
  const factory AllTimeStats({
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int seasons,
    @NumDoubleConverter() required double total_pf,
    @NumDoubleConverter() required double total_pa,
    @NumIntConverter() required int wins,
    @NumIntConverter() required int losses,
    @NumIntConverter() required int ties,
    @NumIntConverter() required int games,
    @NumDoubleNullableConverter() double? ppg,
    @NumDoubleNullableConverter() double? papg,
    @NumDoubleNullableConverter() double? win_pct,
    @NumIntConverter() required int playoff_appearances,
  }) = _AllTimeStats;

  factory AllTimeStats.fromJson(Map<String, dynamic> json) =>
      _$AllTimeStatsFromJson(json);
}

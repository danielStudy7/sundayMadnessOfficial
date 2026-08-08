// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'open_matchup.freezed.dart';
part 'open_matchup.g.dart';

@freezed
abstract class OpenMatchup with _$OpenMatchup {
  const factory OpenMatchup({
    required String matchup_id,
    required String season_id,
    required String league_id,
    @NumIntConverter() required int year,
    @NumIntConverter() required int week,
    required String home_manager_id,
    required String home_name,
    required String away_manager_id,
    required String away_name,
    @Default(false) bool has_picked,
    String? my_pick,
  }) = _OpenMatchup;

  factory OpenMatchup.fromJson(Map<String, dynamic> json) =>
      _$OpenMatchupFromJson(json);
}

// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'matchup.freezed.dart';
part 'matchup.g.dart';

@freezed
abstract class Matchup with _$Matchup {
  const factory Matchup({
    required String id,
    required String season_id,
    @NumIntConverter() required int week,
    @Default(false) bool is_playoff,
    @Default(false) bool is_consolation,
    @Default(true) bool is_final,
    required String home_manager_id,
    required String away_manager_id,
    @NumDoubleConverter() required double home_points,
    @NumDoubleConverter() required double away_points,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _Matchup;

  factory Matchup.fromJson(Map<String, dynamic> json) =>
      _$MatchupFromJson(json);
}

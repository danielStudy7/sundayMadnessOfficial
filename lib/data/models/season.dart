// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'season.freezed.dart';
part 'season.g.dart';

@freezed
abstract class Season with _$Season {
  const factory Season({
    required String id,
    required String league_id,
    @NumIntConverter() required int year,
    @NumIntNullableConverter() int? regular_season_games,
    @NumIntNullableConverter() int? num_teams,
    @Default(false) bool is_complete,
    String? champion_id,
    String? runner_up_id,
    String? toilet_bowl_id,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _Season;

  factory Season.fromJson(Map<String, dynamic> json) => _$SeasonFromJson(json);
}

// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'season_entry.freezed.dart';
part 'season_entry.g.dart';

@freezed
abstract class SeasonEntry with _$SeasonEntry {
  const factory SeasonEntry({
    required String id,
    required String season_id,
    required String manager_id,
    @NumDoubleConverter() @Default(0) double points_for,
    @NumDoubleConverter() @Default(0) double points_against,
    @NumIntConverter() @Default(0) int wins,
    @NumIntConverter() @Default(0) int losses,
    @NumIntConverter() @Default(0) int ties,
    @NumIntNullableConverter() int? regular_season_rank,
    @NumIntNullableConverter() int? final_rank,
    @Default(false) bool made_playoffs,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _SeasonEntry;

  factory SeasonEntry.fromJson(Map<String, dynamic> json) =>
      _$SeasonEntryFromJson(json);
}

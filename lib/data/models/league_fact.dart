// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'league_fact.freezed.dart';
part 'league_fact.g.dart';

@freezed
abstract class LeagueFact with _$LeagueFact {
  const factory LeagueFact({
    required String league_id,
    required String category,
    String? manager_id,
    @NumIntNullableConverter() int? year,
    required String fact,
  }) = _LeagueFact;

  factory LeagueFact.fromJson(Map<String, dynamic> json) =>
      _$LeagueFactFromJson(json);
}

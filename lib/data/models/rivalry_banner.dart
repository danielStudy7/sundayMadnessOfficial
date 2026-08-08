// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'rivalry_banner.freezed.dart';
part 'rivalry_banner.g.dart';

@freezed
abstract class RivalryBanner with _$RivalryBanner {
  const factory RivalryBanner({
    required String matchup_id,
    required String season_id,
    required String league_id,
    @NumIntConverter() required int week,
    required String manager_id,
    required String opponent_id,
    required String manager_name,
    required String opponent_name,
    @NumIntConverter() required int h2h_games,
    @NumIntConverter() required int h2h_wins,
    @NumIntConverter() required int h2h_losses,
    @NumIntConverter() required int h2h_ties,
    @NumDoubleNullableConverter() double? avg_pf,
    @NumDoubleNullableConverter() double? avg_pa,
    @NumIntNullableConverter() int? last_meeting_week,
    @NumIntNullableConverter() int? last_meeting_year,
    @NumDoubleNullableConverter() double? last_pf,
    @NumDoubleNullableConverter() double? last_pa,
  }) = _RivalryBanner;

  factory RivalryBanner.fromJson(Map<String, dynamic> json) =>
      _$RivalryBannerFromJson(json);
}

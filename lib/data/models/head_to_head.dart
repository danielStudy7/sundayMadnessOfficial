// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'head_to_head.freezed.dart';
part 'head_to_head.g.dart';

@freezed
abstract class HeadToHead with _$HeadToHead {
  const factory HeadToHead({
    required String manager_id,
    required String opponent_id,
    @NumIntConverter() required int games,
    @NumIntConverter() required int wins,
    @NumIntConverter() required int losses,
    @NumIntConverter() required int ties,
    @NumDoubleNullableConverter() double? avg_pf,
    @NumDoubleNullableConverter() double? avg_pa,
    @NumDoubleNullableConverter() double? biggest_win_margin,
  }) = _HeadToHead;

  factory HeadToHead.fromJson(Map<String, dynamic> json) =>
      _$HeadToHeadFromJson(json);
}

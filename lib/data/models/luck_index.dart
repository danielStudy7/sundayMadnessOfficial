// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'luck_index.freezed.dart';
part 'luck_index.g.dart';

@freezed
abstract class LuckIndex with _$LuckIndex {
  const factory LuckIndex({
    required String manager_id,
    required String display_name,
    @NumDoubleNullableConverter() double? actual_win_pct,
    @NumDoubleNullableConverter() double? expected_win_pct,
    @NumDoubleNullableConverter() double? luck,
  }) = _LuckIndex;

  factory LuckIndex.fromJson(Map<String, dynamic> json) =>
      _$LuckIndexFromJson(json);
}

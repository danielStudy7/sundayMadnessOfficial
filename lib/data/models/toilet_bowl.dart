// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'toilet_bowl.freezed.dart';
part 'toilet_bowl.g.dart';

@freezed
abstract class ToiletBowl with _$ToiletBowl {
  const factory ToiletBowl({
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int last_places,
    @NumIntNullableConverter() int? best_finish,
    @NumDoubleNullableConverter() double? avg_finish,
  }) = _ToiletBowl;

  factory ToiletBowl.fromJson(Map<String, dynamic> json) =>
      _$ToiletBowlFromJson(json);
}

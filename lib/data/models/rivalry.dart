// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'rivalry.freezed.dart';
part 'rivalry.g.dart';

@freezed
abstract class Rivalry with _$Rivalry {
  const factory Rivalry({
    required String manager_a,
    required String manager_b,
    @NumIntConverter() required int total_games,
    @NumIntConverter() required int balance,
  }) = _Rivalry;

  factory Rivalry.fromJson(Map<String, dynamic> json) =>
      _$RivalryFromJson(json);
}

// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade_side_blind.freezed.dart';
part 'trade_side_blind.g.dart';

@freezed
abstract class TradeSideBlind with _$TradeSideBlind {
  const factory TradeSideBlind({
    required String trade_id,
    required String season_id,
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int players_received,
    @JsonKey(fromJson: tradeSideBlindPlayersFromJson)
    required List<Map<String, dynamic>> players,
  }) = _TradeSideBlind;

  factory TradeSideBlind.fromJson(Map<String, dynamic> json) =>
      _$TradeSideBlindFromJson(json);
}

List<Map<String, dynamic>> tradeSideBlindPlayersFromJson(Object? json) {
  if (json == null) return const [];
  return (json as List)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList(growable: false);
}

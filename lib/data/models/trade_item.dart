// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade_item.freezed.dart';
part 'trade_item.g.dart';

@freezed
abstract class TradeItem with _$TradeItem {
  const factory TradeItem({
    required String id,
    required String trade_id,
    required String from_manager_id,
    required String to_manager_id,
    required String player_id,
    @NumDoubleNullableConverter() double? points_after,
  }) = _TradeItem;

  factory TradeItem.fromJson(Map<String, dynamic> json) =>
      _$TradeItemFromJson(json);
}

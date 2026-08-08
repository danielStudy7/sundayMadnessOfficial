// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trade.freezed.dart';
part 'trade.g.dart';

@freezed
abstract class Trade with _$Trade {
  const factory Trade({
    required String id,
    required String season_id,
    @NumIntNullableConverter() int? week,
    DateTime? executed_at,
    String? note,
    DateTime? created_at,
  }) = _Trade;

  factory Trade.fromJson(Map<String, dynamic> json) => _$TradeFromJson(json);
}

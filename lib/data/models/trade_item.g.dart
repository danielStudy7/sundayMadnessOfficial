// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeItem _$TradeItemFromJson(Map<String, dynamic> json) => _TradeItem(
  id: json['id'] as String,
  trade_id: json['trade_id'] as String,
  from_manager_id: json['from_manager_id'] as String,
  to_manager_id: json['to_manager_id'] as String,
  player_id: json['player_id'] as String,
  points_after: const NumDoubleNullableConverter().fromJson(
    json['points_after'],
  ),
);

Map<String, dynamic> _$TradeItemToJson(_TradeItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trade_id': instance.trade_id,
      'from_manager_id': instance.from_manager_id,
      'to_manager_id': instance.to_manager_id,
      'player_id': instance.player_id,
      'points_after': const NumDoubleNullableConverter().toJson(
        instance.points_after,
      ),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_side_blind.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TradeSideBlind _$TradeSideBlindFromJson(Map<String, dynamic> json) =>
    _TradeSideBlind(
      trade_id: json['trade_id'] as String,
      season_id: json['season_id'] as String,
      manager_id: json['manager_id'] as String,
      display_name: json['display_name'] as String,
      players_received: const NumIntConverter().fromJson(
        json['players_received'],
      ),
      players: tradeSideBlindPlayersFromJson(json['players']),
    );

Map<String, dynamic> _$TradeSideBlindToJson(
  _TradeSideBlind instance,
) => <String, dynamic>{
  'trade_id': instance.trade_id,
  'season_id': instance.season_id,
  'manager_id': instance.manager_id,
  'display_name': instance.display_name,
  'players_received': const NumIntConverter().toJson(instance.players_received),
  'players': instance.players,
};

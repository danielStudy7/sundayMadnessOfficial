// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Trade _$TradeFromJson(Map<String, dynamic> json) => _Trade(
  id: json['id'] as String,
  season_id: json['season_id'] as String,
  week: const NumIntNullableConverter().fromJson(json['week']),
  executed_at: json['executed_at'] == null
      ? null
      : DateTime.parse(json['executed_at'] as String),
  note: json['note'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$TradeToJson(_Trade instance) => <String, dynamic>{
  'id': instance.id,
  'season_id': instance.season_id,
  'week': const NumIntNullableConverter().toJson(instance.week),
  'executed_at': instance.executed_at?.toIso8601String(),
  'note': instance.note,
  'created_at': instance.created_at?.toIso8601String(),
};

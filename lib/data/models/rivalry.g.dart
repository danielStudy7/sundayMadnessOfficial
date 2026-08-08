// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rivalry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Rivalry _$RivalryFromJson(Map<String, dynamic> json) => _Rivalry(
  manager_a: json['manager_a'] as String,
  manager_b: json['manager_b'] as String,
  total_games: const NumIntConverter().fromJson(json['total_games']),
  balance: const NumIntConverter().fromJson(json['balance']),
);

Map<String, dynamic> _$RivalryToJson(_Rivalry instance) => <String, dynamic>{
  'manager_a': instance.manager_a,
  'manager_b': instance.manager_b,
  'total_games': const NumIntConverter().toJson(instance.total_games),
  'balance': const NumIntConverter().toJson(instance.balance),
};

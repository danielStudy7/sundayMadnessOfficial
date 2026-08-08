// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'head_to_head.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HeadToHead _$HeadToHeadFromJson(Map<String, dynamic> json) => _HeadToHead(
  manager_id: json['manager_id'] as String,
  opponent_id: json['opponent_id'] as String,
  games: const NumIntConverter().fromJson(json['games']),
  wins: const NumIntConverter().fromJson(json['wins']),
  losses: const NumIntConverter().fromJson(json['losses']),
  ties: const NumIntConverter().fromJson(json['ties']),
  avg_pf: const NumDoubleNullableConverter().fromJson(json['avg_pf']),
  avg_pa: const NumDoubleNullableConverter().fromJson(json['avg_pa']),
  biggest_win_margin: const NumDoubleNullableConverter().fromJson(
    json['biggest_win_margin'],
  ),
);

Map<String, dynamic> _$HeadToHeadToJson(_HeadToHead instance) =>
    <String, dynamic>{
      'manager_id': instance.manager_id,
      'opponent_id': instance.opponent_id,
      'games': const NumIntConverter().toJson(instance.games),
      'wins': const NumIntConverter().toJson(instance.wins),
      'losses': const NumIntConverter().toJson(instance.losses),
      'ties': const NumIntConverter().toJson(instance.ties),
      'avg_pf': const NumDoubleNullableConverter().toJson(instance.avg_pf),
      'avg_pa': const NumDoubleNullableConverter().toJson(instance.avg_pa),
      'biggest_win_margin': const NumDoubleNullableConverter().toJson(
        instance.biggest_win_margin,
      ),
    };

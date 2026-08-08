// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goat_ranking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GoatRanking _$GoatRankingFromJson(Map<String, dynamic> json) => _GoatRanking(
  manager_id: json['manager_id'] as String,
  display_name: json['display_name'] as String,
  championships: const NumIntConverter().fromJson(json['championships']),
  win_pct: const NumDoubleNullableConverter().fromJson(json['win_pct']),
  ppg: const NumDoubleNullableConverter().fromJson(json['ppg']),
  playoff_appearances: const NumIntConverter().fromJson(
    json['playoff_appearances'],
  ),
  goat_score: const NumDoubleConverter().fromJson(json['goat_score']),
);

Map<String, dynamic> _$GoatRankingToJson(_GoatRanking instance) =>
    <String, dynamic>{
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'championships': const NumIntConverter().toJson(instance.championships),
      'win_pct': const NumDoubleNullableConverter().toJson(instance.win_pct),
      'ppg': const NumDoubleNullableConverter().toJson(instance.ppg),
      'playoff_appearances': const NumIntConverter().toJson(
        instance.playoff_appearances,
      ),
      'goat_score': const NumDoubleConverter().toJson(instance.goat_score),
    };

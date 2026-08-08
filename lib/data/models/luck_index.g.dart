// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'luck_index.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LuckIndex _$LuckIndexFromJson(Map<String, dynamic> json) => _LuckIndex(
  manager_id: json['manager_id'] as String,
  display_name: json['display_name'] as String,
  actual_win_pct: const NumDoubleNullableConverter().fromJson(
    json['actual_win_pct'],
  ),
  expected_win_pct: const NumDoubleNullableConverter().fromJson(
    json['expected_win_pct'],
  ),
  luck: const NumDoubleNullableConverter().fromJson(json['luck']),
);

Map<String, dynamic> _$LuckIndexToJson(_LuckIndex instance) =>
    <String, dynamic>{
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'actual_win_pct': const NumDoubleNullableConverter().toJson(
        instance.actual_win_pct,
      ),
      'expected_win_pct': const NumDoubleNullableConverter().toJson(
        instance.expected_win_pct,
      ),
      'luck': const NumDoubleNullableConverter().toJson(instance.luck),
    };

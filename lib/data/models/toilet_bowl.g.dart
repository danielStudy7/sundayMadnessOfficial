// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'toilet_bowl.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ToiletBowl _$ToiletBowlFromJson(Map<String, dynamic> json) => _ToiletBowl(
  manager_id: json['manager_id'] as String,
  display_name: json['display_name'] as String,
  last_places: const NumIntConverter().fromJson(json['last_places']),
  best_finish: const NumIntNullableConverter().fromJson(json['best_finish']),
  avg_finish: const NumDoubleNullableConverter().fromJson(json['avg_finish']),
);

Map<String, dynamic> _$ToiletBowlToJson(
  _ToiletBowl instance,
) => <String, dynamic>{
  'manager_id': instance.manager_id,
  'display_name': instance.display_name,
  'last_places': const NumIntConverter().toJson(instance.last_places),
  'best_finish': const NumIntNullableConverter().toJson(instance.best_finish),
  'avg_finish': const NumDoubleNullableConverter().toJson(instance.avg_finish),
};

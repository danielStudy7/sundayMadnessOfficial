// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trophy_room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TrophyRoom _$TrophyRoomFromJson(Map<String, dynamic> json) => _TrophyRoom(
  manager_id: json['manager_id'] as String,
  display_name: json['display_name'] as String,
  championships: const NumIntConverter().fromJson(json['championships']),
  runner_ups: const NumIntConverter().fromJson(json['runner_ups']),
  toilet_bowls: const NumIntConverter().fromJson(json['toilet_bowls']),
  regular_season_titles: const NumIntConverter().fromJson(
    json['regular_season_titles'],
  ),
);

Map<String, dynamic> _$TrophyRoomToJson(_TrophyRoom instance) =>
    <String, dynamic>{
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'championships': const NumIntConverter().toJson(instance.championships),
      'runner_ups': const NumIntConverter().toJson(instance.runner_ups),
      'toilet_bowls': const NumIntConverter().toJson(instance.toilet_bowls),
      'regular_season_titles': const NumIntConverter().toJson(
        instance.regular_season_titles,
      ),
    };

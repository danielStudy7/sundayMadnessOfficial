// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manager_achievement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ManagerAchievement _$ManagerAchievementFromJson(Map<String, dynamic> json) =>
    _ManagerAchievement(
      id: json['id'] as String,
      manager_id: json['manager_id'] as String,
      achievement_id: json['achievement_id'] as String,
      season_id: json['season_id'] as String?,
      earned_at: json['earned_at'] == null
          ? null
          : DateTime.parse(json['earned_at'] as String),
      meta: json['meta'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$ManagerAchievementToJson(_ManagerAchievement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'manager_id': instance.manager_id,
      'achievement_id': instance.achievement_id,
      'season_id': instance.season_id,
      'earned_at': instance.earned_at?.toIso8601String(),
      'meta': instance.meta,
    };

// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'manager_achievement.freezed.dart';
part 'manager_achievement.g.dart';

@freezed
abstract class ManagerAchievement with _$ManagerAchievement {
  const factory ManagerAchievement({
    required String id,
    required String manager_id,
    required String achievement_id,
    String? season_id,
    DateTime? earned_at,
    Map<String, dynamic>? meta,
  }) = _ManagerAchievement;

  factory ManagerAchievement.fromJson(Map<String, dynamic> json) =>
      _$ManagerAchievementFromJson(json);
}

import 'package:sunday_madness_official/features/manager/domain/entities/career_rank_point.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_all_time_stats.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_info.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/trophy_room.dart';

/// Aggregiertes Manager-Profil für den Profil-Screen.
class ManagerProfile {
  const ManagerProfile({
    required this.info,
    required this.trophyRoom,
    required this.allTimeStats,
    required this.careerRanks,
  });

  final ManagerInfo info;
  final TrophyRoom trophyRoom;
  final ManagerAllTimeStats allTimeStats;

  /// Nach Jahr aufsteigend sortiert.
  final List<CareerRankPoint> careerRanks;
}

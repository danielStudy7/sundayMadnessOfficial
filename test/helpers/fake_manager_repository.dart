import 'package:sunday_madness_official/features/manager/domain/entities/career_rank_point.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_all_time_stats.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_info.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/manager_profile.dart';
import 'package:sunday_madness_official/features/manager/domain/entities/trophy_room.dart';
import 'package:sunday_madness_official/features/manager/domain/repositories/manager_repository.dart';

class FakeManagerRepository implements ManagerRepository {
  FakeManagerRepository({ManagerProfile? profile})
      : _profile = profile ??
            const ManagerProfile(
              info: ManagerInfo(
                id: 'm1',
                displayName: 'Alice',
                fullName: 'Alice Example',
              ),
              trophyRoom: TrophyRoom(
                championships: 2,
                runnerUps: 1,
                toiletBowls: 0,
                regularSeasonTitles: 3,
              ),
              allTimeStats: ManagerAllTimeStats(
                seasons: 5,
                totalPf: 5500,
                totalPa: 4800,
                wins: 40,
                losses: 25,
                ties: 1,
                games: 66,
                playoffAppearances: 4,
                ppg: 110.2,
                papg: 98.5,
                winPct: 0.615,
              ),
              careerRanks: [
                CareerRankPoint(year: 2021, finalRank: 4),
                CareerRankPoint(year: 2022, finalRank: 1),
                CareerRankPoint(year: 2023, finalRank: 2),
                CareerRankPoint(year: 2024, finalRank: 1),
              ],
            );

  ManagerProfile _profile;
  String? lastUploadedContentType;
  List<int>? lastUploadedBytes;
  var clearAvatarCalls = 0;

  set profile(ManagerProfile value) => _profile = value;

  @override
  Future<ManagerProfile> fetchProfile(String managerId) async {
    if (_profile.info.id != managerId) {
      return ManagerProfile(
        info: ManagerInfo(
          id: managerId,
          displayName: _profile.info.displayName,
          fullName: _profile.info.fullName,
          avatarUrl: _profile.info.avatarUrl,
          status: _profile.info.status,
        ),
        trophyRoom: _profile.trophyRoom,
        allTimeStats: _profile.allTimeStats,
        careerRanks: _profile.careerRanks,
      );
    }
    return _profile;
  }

  @override
  Future<String> uploadAvatar({
    required List<int> bytes,
    required String contentType,
  }) async {
    lastUploadedBytes = List<int>.from(bytes);
    lastUploadedContentType = contentType;
    const url = 'https://example.com/avatar.png';
    final info = _profile.info;
    _profile = ManagerProfile(
      info: ManagerInfo(
        id: info.id,
        displayName: info.displayName,
        fullName: info.fullName,
        avatarUrl: url,
        status: info.status,
      ),
      trophyRoom: _profile.trophyRoom,
      allTimeStats: _profile.allTimeStats,
      careerRanks: _profile.careerRanks,
    );
    return url;
  }

  @override
  Future<void> clearAvatar() async {
    clearAvatarCalls += 1;
    final info = _profile.info;
    _profile = ManagerProfile(
      info: ManagerInfo(
        id: info.id,
        displayName: info.displayName,
        fullName: info.fullName,
        status: info.status,
      ),
      trophyRoom: _profile.trophyRoom,
      allTimeStats: _profile.allTimeStats,
      careerRanks: _profile.careerRanks,
    );
  }
}

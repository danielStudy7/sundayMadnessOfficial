import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_manager.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/entities/head_to_head_record.dart';
import 'package:sunday_madness_official/features/head_to_head/domain/repositories/head_to_head_repository.dart';

class FakeHeadToHeadRepository implements HeadToHeadRepository {
  FakeHeadToHeadRepository({
    List<HeadToHeadManager>? managers,
    HeadToHeadRecord? record,
  })  : _managers = managers ??
            const [
              HeadToHeadManager(id: 'm1', displayName: 'Alice'),
              HeadToHeadManager(id: 'm2', displayName: 'Bob'),
            ],
        _record = record ??
            const HeadToHeadRecord(
              managerId: 'm1',
              opponentId: 'm2',
              managerName: 'Alice',
              opponentName: 'Bob',
              games: 8,
              wins: 5,
              losses: 3,
              ties: 0,
              avgPf: 110.2,
              avgPa: 101.5,
              biggestWinMargin: 28.0,
              biggestWinWinnerId: 'm1',
              biggestWinWinnerName: 'Alice',
            );

  List<HeadToHeadManager> _managers;
  HeadToHeadRecord? _record;

  set managers(List<HeadToHeadManager> value) => _managers = value;
  set record(HeadToHeadRecord? value) => _record = value;

  @override
  Future<List<HeadToHeadManager>> fetchLeagueManagers(String leagueId) async {
    return List<HeadToHeadManager>.unmodifiable(_managers);
  }

  @override
  Future<HeadToHeadRecord?> fetchHeadToHead({
    required String leagueId,
    required String managerId,
    required String opponentId,
  }) async {
    if (_record == null) {
      return null;
    }
    if (_record!.managerId != managerId ||
        _record!.opponentId != opponentId) {
      return null;
    }
    return _record;
  }
}

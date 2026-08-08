import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/features/import/data/excel/excel_workbook_parser.dart';
import 'package:sunday_madness_official/features/import/domain/entities/workbook_data.dart';
import 'package:sunday_madness_official/features/import/domain/failures/import_failure.dart';
import 'package:sunday_madness_official/features/import/domain/repositories/season_import_repository.dart';

/// Schreibt Excel-Saison-Summen über den User-JWT (RLS).
///
/// Manager: SELECT + INSERT (kein Upsert — `managers_self_update` erlaubt
/// Updates nur am eigenen Manager). Seasons/Entries: Upsert für League-Admins.
class SupabaseSeasonImportRepository implements SeasonImportRepository {
  SupabaseSeasonImportRepository({SupabaseClient? client})
      : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  @override
  Future<SeasonImportResult> importExcel({
    required String leagueId,
    required List<int> bytes,
  }) {
    return _guard(() async {
      final WorkbookData data;
      try {
        data = parseWorkbook(bytes);
      } on FormatException {
        throw const ImportInvalidFileFailure();
      }

      if (data.seasons.isEmpty) {
        throw const ImportInvalidFileFailure();
      }

      final managerIds = await _ensureManagers(data.managers);

      for (final season in data.seasons) {
        final championId = season.championName == null
            ? null
            : managerIds[season.championName!];
        if (season.championName != null && championId == null) {
          throw ImportUnknownFailure(
            detail: 'Champion "${season.championName}" ohne Manager-ID '
                '(Jahr ${season.year}).',
          );
        }

        final seasonRows = await _client
            .from('seasons')
            .upsert(
              {
                'league_id': leagueId,
                'year': season.year,
                'regular_season_games': season.regularSeasonGames,
                'num_teams': season.numTeams,
                'is_complete': true,
                'champion_id': championId,
              },
              onConflict: 'league_id,year',
            )
            .select('id');

        if (seasonRows.isEmpty) {
          // Leeres Ergebnis = oft fehlende Admin-Rechte (RLS filtert weg).
          throw const ImportPermissionFailure();
        }
        final seasonId = seasonRows.first['id'] as String;

        final entryRows = season.entries
            .map(
              (e) => {
                'season_id': seasonId,
                'manager_id': managerIds[e.displayName]!,
                'points_for': e.pointsFor,
                'points_against': e.pointsAgainst,
                'wins': e.wins,
                'losses': e.losses,
                'ties': e.ties,
                'regular_season_rank': e.regularSeasonRank,
                'final_rank': e.finalRank,
                'made_playoffs': e.madePlayoffs,
              },
            )
            .toList(growable: false);

        await _client.from('season_entries').upsert(
              entryRows,
              onConflict: 'season_id,manager_id',
            );
      }

      return SeasonImportResult(
        managerCount: managerIds.length,
        seasonCount: data.seasons.length,
        warnings: data.warnings,
      );
    });
  }

  /// Bestehende Manager per display_name wiederverwenden, fehlende anlegen.
  ///
  /// Wichtig: `status` (Enum aus 0007) wird hier **nicht** mitgeschickt.
  /// PostgREST liefert sonst leicht 400, wenn die Migration fehlt oder der
  /// Schema-Cache das Enum noch nicht kennt. `is_active` reicht für den Import;
  /// der Sync-Trigger setzt `status` mit, sobald 0007 aktiv ist.
  Future<Map<String, String>> _ensureManagers(
    Map<String, String> managers,
  ) async {
    final names = managers.keys.toList(growable: false);
    final existingRows = await _client
        .from('managers')
        .select('id, display_name')
        .inFilter('display_name', names);

    final ids = <String, String>{
      for (final row in existingRows)
        row['display_name'] as String: row['id'] as String,
    };

    final missing = names.where((name) => !ids.containsKey(name)).toList();
    if (missing.isEmpty) {
      return ids;
    }

    // Einzeln inserten: bei Bulk+Enum war die Fehlerdiagnose undurchsichtig,
    // und ein einzelner Bad Request hat den ganzen Batch gekippt.
    for (final name in missing) {
      final isActive = managers[name] == 'active';
      final inserted = await _client
          .from('managers')
          .insert({
            'display_name': name,
            'is_active': isActive,
          })
          .select('id, display_name')
          .single();

      ids[inserted['display_name'] as String] = inserted['id'] as String;
    }

    if (ids.length < names.length) {
      throw ImportUnknownFailure(
        detail: 'Manager unvollständig: ${ids.length}/${names.length}.',
      );
    }
    return ids;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ImportFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw _mapPostgrest(error);
    } on AuthException {
      throw const ImportPermissionFailure();
    } catch (error) {
      final message = error.toString().toLowerCase();
      if (message.contains('network') ||
          message.contains('socket') ||
          message.contains('failed host lookup') ||
          message.contains('timeout')) {
        throw const ImportNetworkFailure();
      }
      throw ImportUnknownFailure(detail: error.toString());
    }
  }

  ImportFailure _mapPostgrest(PostgrestException error) {
    final detail = [
      if (error.code != null && error.code!.isNotEmpty) error.code,
      error.message,
      if (error.details != null) error.details.toString(),
      if (error.hint != null) error.hint,
    ].where((part) => part != null && part.toString().trim().isNotEmpty).join(' — ');

    return switch (error.code) {
      '42501' || '403' => const ImportPermissionFailure(),
      '401' || 'PGRST301' => const ImportPermissionFailure(),
      _ => () {
          final message = error.message.toLowerCase();
          if (message.contains('row-level security') ||
              message.contains('permission denied')) {
            return const ImportPermissionFailure();
          }
          return ImportUnknownFailure(detail: detail);
        }(),
    };
  }
}

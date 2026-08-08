// Excel → Supabase Import für historische Saison-Summen (M4b / CLI).
//
// Verwendung:
//   dart run tool/import_excel.dart --dry-run [Pfad.xlsx]
//   dart run tool/import_excel.dart [Pfad.xlsx]
//
// Env (nur Live-Import):
//   SUPABASE_URL
//   SUPABASE_SERVICE_ROLE_KEY
//   LEAGUE_ID

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:sunday_madness_official/features/import/data/excel/excel_workbook_parser.dart';
import 'package:sunday_madness_official/features/import/domain/entities/workbook_data.dart';

void main(List<String> args) async {
  final dryRun = args.contains('--dry-run');
  final pathArgs = args.where((a) => !a.startsWith('--')).toList();
  final filePath = pathArgs.isEmpty ? 'Privat2.xlsx' : pathArgs.first;

  final file = File(filePath);
  if (!file.existsSync()) {
    stderr.writeln('Datei nicht gefunden: $filePath');
    exitCode = 1;
    return;
  }

  final workbook = parseWorkbook(file.readAsBytesSync());
  printPlan(workbook);

  if (dryRun) {
    stdout.writeln('\nDry-Run — keine DB-Schreibvorgänge.');
    return;
  }

  final url = Platform.environment['SUPABASE_URL']?.trim() ?? '';
  final key = Platform.environment['SUPABASE_SERVICE_ROLE_KEY']?.trim() ?? '';
  final leagueId = Platform.environment['LEAGUE_ID']?.trim() ?? '';
  if (url.isEmpty || key.isEmpty || leagueId.isEmpty) {
    stderr.writeln(
      'Live-Import braucht SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY und LEAGUE_ID.',
    );
    exitCode = 1;
    return;
  }

  final client = SupabaseRest(baseUrl: url, serviceRoleKey: key);
  await importWorkbook(client: client, leagueId: leagueId, data: workbook);
  stdout.writeln('\nImport abgeschlossen.');
}

void printPlan(WorkbookData data) {
  stdout.writeln('=== Manager (${data.managers.length}) ===');
  final names = data.managers.keys.toList()..sort();
  for (final name in names) {
    stdout.writeln('  - $name  [${data.managers[name]}]');
  }

  stdout.writeln('\n=== Seasons ===');
  for (final s in data.seasons) {
    stdout.writeln(
      '\n${s.year}: GPPS=${s.regularSeasonGames}, '
      'teams=${s.numTeams}, champion=${s.championName ?? "—"}',
    );
    final sorted = [...s.entries]
      ..sort((a, b) => a.finalRank.compareTo(b.finalRank));
    stdout.writeln(
      '  ${'final'.padLeft(5)} ${'rs'.padLeft(4)}  '
      '${'W-L-T'.padRight(8)} ${'PF'.padLeft(8)} ${'PA'.padLeft(8)}  '
      'PO  Name',
    );
    for (final e in sorted) {
      final rec = '${e.wins}-${e.losses}-${e.ties}';
      stdout.writeln(
        '  ${e.finalRank.toString().padLeft(5)} '
        '${e.regularSeasonRank.toString().padLeft(4)}  '
        '${rec.padRight(8)} '
        '${e.pointsFor.toStringAsFixed(2).padLeft(8)} '
        '${e.pointsAgainst.toStringAsFixed(2).padLeft(8)}  '
        '${e.madePlayoffs ? "Y" : "n"}   ${e.displayName}',
      );
    }
  }

  if (data.warnings.isNotEmpty) {
    stdout.writeln('\n=== Warnings ===');
    for (final w in data.warnings) {
      stdout.writeln('  ! $w');
    }
  }
}

class SupabaseRest {
  SupabaseRest({required this.baseUrl, required this.serviceRoleKey})
      : _client = http.Client();

  final String baseUrl;
  final String serviceRoleKey;
  final http.Client _client;

  Map<String, String> get _headers => {
        'apikey': serviceRoleKey,
        'Authorization': 'Bearer $serviceRoleKey',
        'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates,return=representation',
      };

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base/rest/v1/$path').replace(queryParameters: query);
  }

  Future<List<Map<String, dynamic>>> upsert({
    required String table,
    required List<Map<String, dynamic>> rows,
    required String onConflict,
  }) async {
    if (rows.isEmpty) return const [];
    final res = await _client.post(
      _uri(table, {'on_conflict': onConflict}),
      headers: _headers,
      body: jsonEncode(rows),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException(
        'Upsert $table failed (${res.statusCode}): ${res.body}',
      );
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! List) {
      throw StateError('Unexpected response for $table: ${res.body}');
    }
    return decoded
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(growable: false);
  }

  void close() => _client.close();
}

Future<void> importWorkbook({
  required SupabaseRest client,
  required String leagueId,
  required WorkbookData data,
}) async {
  try {
    final managerRows = data.managers.entries
        .map(
          (e) => {
            'display_name': e.key,
            'status': e.value,
            'is_active': e.value == 'active',
          },
        )
        .toList(growable: false);

    stdout.writeln('Upsert managers (${managerRows.length})…');
    final upsertedManagers = await client.upsert(
      table: 'managers',
      rows: managerRows,
      onConflict: 'display_name',
    );
    final managerIds = <String, String>{
      for (final row in upsertedManagers)
        (row['display_name'] as String): row['id'] as String,
    };
    if (managerIds.length < data.managers.length) {
      throw StateError(
        'Manager-Upsert unvollständig: ${managerIds.length}/'
        '${data.managers.length}. Response: $upsertedManagers',
      );
    }

    for (final season in data.seasons) {
      final championId = season.championName == null
          ? null
          : managerIds[season.championName!];
      if (season.championName != null && championId == null) {
        throw StateError(
          'Champion "${season.championName}" ohne Manager-ID '
          '(Jahr ${season.year}).',
        );
      }

      stdout.writeln('Upsert season ${season.year}…');
      final seasonRows = await client.upsert(
        table: 'seasons',
        rows: [
          {
            'league_id': leagueId,
            'year': season.year,
            'regular_season_games': season.regularSeasonGames,
            'num_teams': season.numTeams,
            'is_complete': true,
            'champion_id': championId,
          },
        ],
        onConflict: 'league_id,year',
      );
      if (seasonRows.isEmpty) {
        throw StateError('Season ${season.year}: leere Upsert-Antwort.');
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

      stdout.writeln(
        '  Upsert season_entries (${entryRows.length}) für ${season.year}…',
      );
      await client.upsert(
        table: 'season_entries',
        rows: entryRows,
        onConflict: 'season_id,manager_id',
      );
    }
  } finally {
    client.close();
  }
}

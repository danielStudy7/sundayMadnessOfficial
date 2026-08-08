// Excel → Supabase Import für historische Saison-Summen (M4b).
//
// Einmaliges CLI-Werkzeug — die App liest nur die persistierten DB-Zeilen,
// niemals die Excel-Datei.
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

import 'package:excel/excel.dart';
import 'package:http/http.dart' as http;

/// Manager ohne Excel-Stats-Spalte, aber mit Champion-Eintrag / Historie.
const _knownLeftManagers = <String>{'Felix'};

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

// ---------------------------------------------------------------------------
// Parsing
// ---------------------------------------------------------------------------

class WorkbookData {
  WorkbookData({
    required this.managers,
    required this.seasons,
    required this.warnings,
  });

  /// display_name → status (`active` | `ausgetreten`)
  final Map<String, String> managers;
  final List<SeasonDraft> seasons;
  final List<String> warnings;
}

class SeasonDraft {
  SeasonDraft({
    required this.year,
    required this.regularSeasonGames,
    required this.championName,
    required this.entries,
  });

  final int year;
  final int regularSeasonGames;
  final String? championName;
  final List<EntryDraft> entries;

  int get numTeams => entries.length;
}

class EntryDraft {
  EntryDraft({
    required this.displayName,
    required this.pointsFor,
    required this.pointsAgainst,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.regularSeasonRank,
    required this.finalRank,
    required this.madePlayoffs,
  });

  final String displayName;
  final double pointsFor;
  final double pointsAgainst;
  final int wins;
  final int losses;
  final int ties;
  final int regularSeasonRank;
  final int finalRank;
  final bool madePlayoffs;
}

WorkbookData parseWorkbook(List<int> bytes) {
  final excel = Excel.decodeBytes(bytes);
  final sheet =
      excel.tables['Tabelle1'] ??
      (excel.tables.isEmpty ? null : excel.tables.values.first);
  if (sheet == null) {
    throw StateError('Keine Tabelle in der Excel-Datei gefunden.');
  }

  final warnings = <String>[];

  // Row 1 (index 0): header — managers start at column C (index 2).
  // Nicht sheet.maxColumns nutzen (excel meldet oft XFD/16384).
  final headerRow = sheet.rows.isEmpty ? const <Data?>[] : sheet.rows.first;
  final managerCols = <int, String>{};
  for (var c = 2; c < headerRow.length; c++) {
    final name = _asString(headerRow[c]?.value);
    if (name == null || name.isEmpty) continue;
    if (name == 'Points' || name == 'GPPS') continue;
    managerCols[c] = name;
  }
  if (managerCols.isEmpty) {
    throw StateError('Keine Manager-Spalten in Zeile 1 gefunden.');
  }

  final pointsByYear = <int, Map<String, double>>{};
  final gamesByYear = <int, int>{};
  // Data rows 2–7 (indices 1–6): GPPS | year | points…
  for (var r = 1; r <= 6; r++) {
    final year = _asInt(_cell(sheet, 1, r));
    final gpps = _asInt(_cell(sheet, 0, r));
    if (year == null) continue;
    if (gpps == null) {
      warnings.add('Jahr $year: kein GPPS — übersprungen.');
      continue;
    }
    gamesByYear[year] = gpps;
    final row = <String, double>{};
    for (final e in managerCols.entries) {
      final pf = _asDouble(_cell(sheet, e.key, r));
      if (pf != null) row[e.value] = pf;
    }
    if (row.isEmpty) {
      warnings.add('Jahr $year: keine Points-For-Werte — übersprungen.');
      continue;
    }
    pointsByYear[year] = row;
  }

  final againstByYear = <int, Map<String, double>>{};
  // Rows 17–22 (indices 16–21)
  for (var r = 16; r <= 21; r++) {
    final year = _asInt(_cell(sheet, 1, r));
    if (year == null || !pointsByYear.containsKey(year)) continue;
    final row = <String, double>{};
    for (final e in managerCols.entries) {
      final pa = _asDouble(_cell(sheet, e.key, r));
      if (pa != null) row[e.value] = pa;
    }
    againstByYear[year] = row;
  }

  final recordByYear = <int, Map<String, (int, int, int)>>{};
  // Rows 32–37 (indices 31–36)
  for (var r = 31; r <= 36; r++) {
    final year = _asInt(_cell(sheet, 1, r));
    if (year == null || !pointsByYear.containsKey(year)) continue;
    final row = <String, (int, int, int)>{};
    for (final e in managerCols.entries) {
      final raw = _asString(_cell(sheet, e.key, r));
      if (raw == null || raw.isEmpty) continue;
      final parsed = _parseRecord(raw);
      if (parsed == null) {
        warnings.add('Jahr $year / ${e.value}: Record "$raw" unlesbar.');
        continue;
      }
      row[e.value] = parsed;
    }
    recordByYear[year] = row;
  }

  final champions = <int, String>{};
  // Rows 43–48 (indices 42–47), values like "2019 - Safak"
  for (var r = 42; r <= 47; r++) {
    // First champion cell is B43; A43 is label "CHAMPIONS "
    final raw =
        _asString(_cell(sheet, 1, r)) ?? _asString(_cell(sheet, 0, r));
    if (raw == null) continue;
    final match = RegExp(r'^(\d{4})\s*-\s*(.+)$').firstMatch(raw.trim());
    if (match == null) continue;
    champions[int.parse(match.group(1)!)] = match.group(2)!.trim();
  }

  final managerStatus = <String, String>{};
  for (final name in managerCols.values) {
    managerStatus[name] = _knownLeftManagers.contains(name)
        ? 'ausgetreten'
        : 'active';
  }
  for (final champ in champions.values) {
    managerStatus.putIfAbsent(
      champ,
      () => _knownLeftManagers.contains(champ) ? 'ausgetreten' : 'active',
    );
  }
  for (final left in _knownLeftManagers) {
    managerStatus[left] = 'ausgetreten';
  }

  final seasons = <SeasonDraft>[];
  final years = pointsByYear.keys.toList()..sort();
  for (final year in years) {
    final pf = pointsByYear[year]!;
    final pa = againstByYear[year] ?? const {};
    final records = recordByYear[year] ?? const {};
    final gpps = gamesByYear[year]!;
    final champ = champions[year];

    final names = pf.keys.toList();
    for (final name in names) {
      if (!pa.containsKey(name)) {
        warnings.add('Jahr $year / $name: points_against fehlt → 0.');
      }
      if (!records.containsKey(name)) {
        warnings.add('Jahr $year / $name: Record fehlt → 0-0-0.');
      }
    }

    // Regular-season order: wins desc, ties desc, PF desc, PA asc.
    names.sort((a, b) {
      final ra = records[a] ?? (0, 0, 0);
      final rb = records[b] ?? (0, 0, 0);
      final byWins = rb.$1.compareTo(ra.$1);
      if (byWins != 0) return byWins;
      final byTies = rb.$3.compareTo(ra.$3);
      if (byTies != 0) return byTies;
      final byPf = (pf[b] ?? 0).compareTo(pf[a] ?? 0);
      if (byPf != 0) return byPf;
      return (pa[a] ?? 0).compareTo(pa[b] ?? 0);
    });

    final rsRank = <String, int>{};
    for (var i = 0; i < names.length; i++) {
      rsRank[names[i]] = i + 1;
    }

    // final_rank: Champion = 1, Rest in Regular-Season-Reihenfolge ab 2.
    // Fehlt der Champion in den Excel-Stats (z.B. Felix 2020), bleibt
    // final_rank = regular_season_rank — sonst würde fälschlich jemand anders #1.
    final finalRank = <String, int>{};
    final orderedForFinal = List<String>.from(names);
    final champInTable = champ != null && orderedForFinal.contains(champ);
    if (champInTable) {
      orderedForFinal
        ..remove(champ)
        ..insert(0, champ!);
      for (var i = 0; i < orderedForFinal.length; i++) {
        finalRank[orderedForFinal[i]] = i + 1;
      }
    } else {
      if (champ != null) {
        warnings.add(
          'Jahr $year: Champion "$champ" hat keine Points-Zeile — '
          'Manager/champion_id werden gesetzt, final_rank folgt der '
          'Regular Season (kein Stub-Entry mit 0-Stats).',
        );
      }
      for (final name in names) {
        finalRank[name] = rsRank[name]!;
      }
    }

    final playoffCutoff = (names.length / 2).ceil();
    final entries = <EntryDraft>[];
    for (final name in names) {
      final rec = records[name] ?? (0, 0, 0);
      final rank = rsRank[name]!;
      entries.add(
        EntryDraft(
          displayName: name,
          pointsFor: pf[name]!,
          pointsAgainst: pa[name] ?? 0,
          wins: rec.$1,
          losses: rec.$2,
          ties: rec.$3,
          regularSeasonRank: rank,
          finalRank: finalRank[name]!,
          madePlayoffs: rank <= playoffCutoff,
        ),
      );
    }

    // num_teams zählt Excel-Teilnehmer; Champion ohne Stats erhöht nicht.
    seasons.add(
      SeasonDraft(
        year: year,
        regularSeasonGames: gpps,
        championName: champ,
        entries: entries,
      ),
    );
  }

  for (final year in champions.keys) {
    if (!pointsByYear.containsKey(year)) {
      warnings.add(
        'Champion für $year vorhanden, aber keine Points-Daten — keine Season.',
      );
    }
  }

  return WorkbookData(
    managers: managerStatus,
    seasons: seasons,
    warnings: warnings,
  );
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

// ---------------------------------------------------------------------------
// Supabase REST
// ---------------------------------------------------------------------------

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
    // PostgREST kann bei partial return fehlende liefern — absichern.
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

// ---------------------------------------------------------------------------
// Cell helpers (excel 4.x CellValue)
// ---------------------------------------------------------------------------

CellValue? _cell(Sheet sheet, int columnIndex, int rowIndex) {
  return sheet
      .cell(CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex))
      .value;
}

String? _asString(CellValue? value) {
  if (value == null) return null;
  if (value is TextCellValue) return value.value.toString().trim();
  if (value is IntCellValue) return value.value.toString();
  if (value is DoubleCellValue) {
    final v = value.value;
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }
  return value.toString().trim();
}

int? _asInt(CellValue? value) {
  if (value == null) return null;
  if (value is IntCellValue) return value.value;
  if (value is DoubleCellValue) return value.value.round();
  if (value is TextCellValue) return int.tryParse(value.value.toString().trim());
  return int.tryParse(value.toString());
}

double? _asDouble(CellValue? value) {
  if (value == null) return null;
  if (value is DoubleCellValue) return value.value;
  if (value is IntCellValue) return value.value.toDouble();
  if (value is TextCellValue) {
    return double.tryParse(value.value.toString().trim().replaceAll(',', '.'));
  }
  return double.tryParse(value.toString());
}

/// Parses "9-5", "9-5-1", "11-4".
(int, int, int)? _parseRecord(String raw) {
  final parts = raw.trim().split(RegExp(r'\s*-\s*'));
  if (parts.length < 2 || parts.length > 3) return null;
  final w = int.tryParse(parts[0]);
  final l = int.tryParse(parts[1]);
  final t = parts.length == 3 ? int.tryParse(parts[2]) : 0;
  if (w == null || l == null || t == null) return null;
  return (w, l, t);
}

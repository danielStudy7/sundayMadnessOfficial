import 'package:excel/excel.dart';
import 'package:sunday_madness_official/features/import/domain/entities/workbook_data.dart';

/// Manager ohne Excel-Stats-Spalte, aber mit Champion-Eintrag / Historie.
const knownLeftManagers = <String>{'Felix'};

/// Parst Saison-Summen aus dem Privat2.xlsx-Layout.
WorkbookData parseWorkbook(List<int> bytes) {
  final excel = Excel.decodeBytes(bytes);
  final sheet =
      excel.tables['Tabelle1'] ??
      (excel.tables.isEmpty ? null : excel.tables.values.first);
  if (sheet == null) {
    throw const FormatException('Keine Tabelle in der Excel-Datei gefunden.');
  }

  final warnings = <String>[];

  // Row 1 (index 0): header — managers start at column C (index 2).
  final headerRow = sheet.rows.isEmpty ? const <Data?>[] : sheet.rows.first;
  final managerCols = <int, String>{};
  for (var c = 2; c < headerRow.length; c++) {
    final name = _asString(headerRow[c]?.value);
    if (name == null || name.isEmpty) continue;
    if (name == 'Points' || name == 'GPPS') continue;
    managerCols[c] = name;
  }
  if (managerCols.isEmpty) {
    throw const FormatException('Keine Manager-Spalten in Zeile 1 gefunden.');
  }

  final pointsByYear = <int, Map<String, double>>{};
  final gamesByYear = <int, int>{};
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
  for (var r = 42; r <= 47; r++) {
    final raw =
        _asString(_cell(sheet, 1, r)) ?? _asString(_cell(sheet, 0, r));
    if (raw == null) continue;
    final match = RegExp(r'^(\d{4})\s*-\s*(.+)$').firstMatch(raw.trim());
    if (match == null) continue;
    champions[int.parse(match.group(1)!)] = match.group(2)!.trim();
  }

  final managerStatus = <String, String>{};
  for (final name in managerCols.values) {
    managerStatus[name] = knownLeftManagers.contains(name)
        ? 'ausgetreten'
        : 'active';
  }
  for (final champ in champions.values) {
    managerStatus.putIfAbsent(
      champ,
      () => knownLeftManagers.contains(champ) ? 'ausgetreten' : 'active',
    );
  }
  for (final left in knownLeftManagers) {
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

    final finalRank = <String, int>{};
    final orderedForFinal = List<String>.from(names);
    final champInTable = champ != null && orderedForFinal.contains(champ);
    if (champInTable) {
      orderedForFinal
        ..remove(champ)
        ..insert(0, champ);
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

CellValue? _cell(Sheet sheet, int columnIndex, int rowIndex) {
  return sheet
      .cell(
        CellIndex.indexByColumnRow(
          columnIndex: columnIndex,
          rowIndex: rowIndex,
        ),
      )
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
  if (value is TextCellValue) {
    return int.tryParse(value.value.toString().trim());
  }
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

(int, int, int)? _parseRecord(String raw) {
  final parts = raw.trim().split(RegExp(r'\s*-\s*'));
  if (parts.length < 2 || parts.length > 3) return null;
  final w = int.tryParse(parts[0]);
  final l = int.tryParse(parts[1]);
  final t = parts.length == 3 ? int.tryParse(parts[2]) : 0;
  if (w == null || l == null || t == null) return null;
  return (w, l, t);
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/stats/domain/entities/all_time_stats_row.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/all_time_stats_table.dart';
import 'package:sunday_madness_official/features/stats/presentation/widgets/stats_empty_state.dart';

const _alice = AllTimeStatsRow(
  managerId: 'm1',
  displayName: 'Alice',
  seasons: 4,
  totalPf: 5304.5,
  totalPa: 4980,
  wins: 31,
  losses: 17,
  ties: 0,
  games: 48,
  playoffAppearances: 3,
  ppg: 110.5,
  papg: 103.8,
  winPct: 0.646,
);

const _bob = AllTimeStatsRow(
  managerId: 'm2',
  displayName: 'Bob',
  seasons: 2,
  totalPf: 2100.5,
  totalPa: 2200,
  wins: 12,
  losses: 13,
  ties: 1,
  games: 26,
  playoffAppearances: 1,
  ppg: 80.8,
  papg: 84.6,
  winPct: 0.48,
);

Future<void> _pump(WidgetTester tester, List<AllTimeStatsRow> rows) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: AllTimeStatsTable(rows: rows)),
    ),
  );
}

void main() {
  testWidgets('zeigt Karriere-Werte in der Reihenfolge der Liste', (
    tester,
  ) async {
    await _pump(tester, const [_alice, _bob]);

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Alice')).dy,
      lessThan(tester.getTopLeft(find.text('Bob')).dy),
    );

    expect(find.text('31–17'), findsOneWidget);
    expect(find.text('12–13–1'), findsOneWidget);
    expect(find.text('64.6 %'), findsOneWidget);
    expect(find.text('110.50'), findsOneWidget);
    expect(find.text('103.80'), findsOneWidget);
  });

  testWidgets('rendert fehlende Werte als Gedankenstrich', (tester) async {
    await _pump(tester, const [
      AllTimeStatsRow(
        managerId: 'm3',
        displayName: 'Chris',
        seasons: 1,
        totalPf: 1000,
        totalPa: 1100,
        wins: 0,
        losses: 0,
        ties: 0,
        games: 0,
        playoffAppearances: 0,
      ),
    ]);

    expect(find.text('–'), findsNWidgets(3));
  });

  testWidgets('läuft in schmalen Fenstern nicht über', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester, const [_alice, _bob]);

    expect(tester.takeException(), isNull);
  });

  testWidgets('zeigt Empty-State ohne Daten', (tester) async {
    await _pump(tester, const []);

    expect(find.byType(StatsEmptyState), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_result_row.dart';
import 'package:sunday_madness_official/features/pickem/presentation/utils/pickem_messages.dart';
import 'package:sunday_madness_official/features/pickem/presentation/widgets/pickem_week_results.dart';

const _correctPick = PickemResultRow(
  pickId: 'p1',
  matchupId: 'mu-1',
  seasonId: 's1',
  week: 1,
  managerId: 'm3',
  predictedWinnerId: 'm1',
  predictedWinnerName: 'Alice',
  homeManagerId: 'm1',
  homeName: 'Alice',
  awayManagerId: 'm2',
  awayName: 'Bob',
  actualWinnerId: 'm1',
  actualWinnerName: 'Alice',
  isCorrect: true,
);

const _missedPick = PickemResultRow(
  matchupId: 'mu-2',
  seasonId: 's1',
  week: 1,
  managerId: 'm3',
  homeManagerId: 'm4',
  homeName: 'Cara',
  awayManagerId: 'm5',
  awayName: 'Dan',
  actualWinnerId: 'm4',
  actualWinnerName: 'Cara',
  isCorrect: false,
);

void main() {
  testWidgets('wertet den Spieltag gegen alle Duelle, nicht nur getippte', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PickemWeekResults(results: [_correctPick, _missedPick]),
          ),
        ),
      ),
    );

    expect(find.text('1/2 richtig'), findsOneWidget);
    expect(find.textContaining(PickemMessages.noPick), findsOneWidget);
    expect(find.textContaining('Tipp: Alice'), findsOneWidget);
    expect(find.text(PickemMessages.missedPickHint), findsOneWidget);
  });
}

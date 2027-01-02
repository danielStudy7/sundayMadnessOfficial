import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_defaults.dart';

void main() {
  const changedDefault = PickemLeagueSettings(
    leagueId: 'l1',
    pickDeadlineDow: 5,
    pickDeadlineHour: 18,
    pickDeadlineMinute: 30,
    closeDow: 1,
    closeHour: 12,
    closeMinute: 0,
  );

  PickemWeekConfig week({
    required int number,
    DateTime? pick,
    DateTime? close,
  }) {
    return PickemWeekConfig(
      seasonId: 's1',
      week: number,
      isClosed: false,
      hasOpenMatchups: true,
      matchupCount: 1,
      pickDeadlineAt: pick,
      closesAt: close,
    );
  }

  group('PickemWeekDefaults', () {
    test('setzt für neue Spieltage den geänderten Liga-Standard', () {
      final from = DateTime(2026, 9, 8, 12); // Dienstag
      final deadlines = PickemWeekDefaults.initialDeadlines(
        changedDefault,
        from: from,
      );

      expect(deadlines.pickDeadline.weekday, DateTime.friday);
      expect(deadlines.pickDeadline.hour, 18);
      expect(deadlines.pickDeadline.minute, 30);
      expect(deadlines.closesAt.weekday, DateTime.monday);
      expect(deadlines.closesAt.hour, 12);
      expect(deadlines.closesAt.isAfter(deadlines.pickDeadline), isTrue);
    });

    test('lässt bestehende Wochen mit eigenen Fristen unangetastet', () {
      final pending = PickemWeekDefaults.weeksNeedingDefaults(
        weeks: [
          week(
            number: 1,
            pick: DateTime(2026, 9, 3, 20),
            close: DateTime(2026, 9, 8, 9),
          ),
          week(number: 2),
        ],
        existingWeekNumbers: const [1],
      );

      expect(pending.map((w) => w.week), [2]);
    });

    test(
      'verwendet nicht den Factory-Default, wenn die Liga schon geändert ist',
      () {
        final factory = PickemWeekDefaults.initialDeadlines(
          const PickemLeagueSettings(
            leagueId: 'l1',
            pickDeadlineDow: 4,
            pickDeadlineHour: 23,
            pickDeadlineMinute: 59,
            closeDow: 2,
            closeHour: 9,
            closeMinute: 0,
          ),
          from: DateTime(2026, 9, 8, 12),
        );
        final changed = PickemWeekDefaults.initialDeadlines(
          changedDefault,
          from: DateTime(2026, 9, 8, 12),
        );

        expect(changed.pickDeadline, isNot(factory.pickDeadline));
        expect(changed.pickDeadline.weekday, isNot(DateTime.thursday));
      },
    );
  });
}

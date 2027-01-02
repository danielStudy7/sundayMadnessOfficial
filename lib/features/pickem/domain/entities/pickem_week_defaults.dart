import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_deadline_suggestions.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';
import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_week_config.dart';

/// Entscheidet, ob ein Spieltag den aktuellen Liga-Standard bekommen soll.
abstract final class PickemWeekDefaults {
  static bool needsInitialDeadlines(PickemWeekConfig week) {
    return week.pickDeadlineAt == null && week.closesAt == null;
  }

  static ({DateTime pickDeadline, DateTime closesAt}) initialDeadlines(
    PickemLeagueSettings settings, {
    DateTime? from,
  }) {
    final pickDeadline = PickemDeadlineSuggestions.suggestPickDeadline(
      settings,
      from: from,
    );
    final closesAt = PickemDeadlineSuggestions.suggestCloseAt(
      settings,
      after: pickDeadline,
    );
    return (pickDeadline: pickDeadline, closesAt: closesAt);
  }

  static List<PickemWeekConfig> weeksNeedingDefaults({
    required List<PickemWeekConfig> weeks,
    required Iterable<int> existingWeekNumbers,
  }) {
    final known = existingWeekNumbers.toSet();
    return [
      for (final week in weeks)
        if (!known.contains(week.week) && needsInitialDeadlines(week)) week,
    ];
  }
}

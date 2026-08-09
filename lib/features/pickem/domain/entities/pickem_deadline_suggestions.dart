import 'package:sunday_madness_official/features/pickem/domain/entities/pickem_league_settings.dart';

/// Berechnet vorgeschlagene Fristen aus Liga-Standards (lokale Zeit).
abstract final class PickemDeadlineSuggestions {
  /// Nächstes Vorkommen von [weekday] (ISO 1–7) um [hour]:[minute] nach [from].
  static DateTime nextWeekdayAt({
    required int weekday,
    required int hour,
    required int minute,
    DateTime? from,
  }) {
    final now = from ?? DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    var delta = (weekday - candidate.weekday) % 7;
    if (delta < 0) {
      delta += 7;
    }
    if (delta == 0 && !candidate.isAfter(now)) {
      delta = 7;
    }
    return candidate.add(Duration(days: delta));
  }

  /// Tip-Frist aus Liga-Standards.
  static DateTime suggestPickDeadline(
    PickemLeagueSettings settings, {
    DateTime? from,
  }) {
    return nextWeekdayAt(
      weekday: settings.pickDeadlineDow,
      hour: settings.pickDeadlineHour,
      minute: settings.pickDeadlineMinute,
      from: from,
    );
  }

  /// Abschlusszeit nach der Tip-Frist (nächstes Vorkommen des Close-DoW).
  static DateTime suggestCloseAt(
    PickemLeagueSettings settings, {
    required DateTime after,
  }) {
    return nextWeekdayAt(
      weekday: settings.closeDow,
      hour: settings.closeHour,
      minute: settings.closeMinute,
      from: after,
    );
  }
}

/// Liga-Standards für Tip-Frist und Spieltag-Abschluss (ISO-Wochentag 1–7).
class PickemLeagueSettings {
  const PickemLeagueSettings({
    required this.leagueId,
    required this.pickDeadlineDow,
    required this.pickDeadlineHour,
    required this.pickDeadlineMinute,
    required this.closeDow,
    required this.closeHour,
    required this.closeMinute,
  });

  final String leagueId;

  /// ISO: 1 = Montag … 7 = Sonntag (Default 4 = Donnerstag).
  final int pickDeadlineDow;
  final int pickDeadlineHour;
  final int pickDeadlineMinute;

  /// ISO: Default 2 = Dienstag.
  final int closeDow;
  final int closeHour;
  final int closeMinute;
}

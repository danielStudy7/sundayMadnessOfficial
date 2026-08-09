/// Rivalen-Banner: anstehendes Duell oder ärgster Rivale.
class RivalryBannerInfo {
  const RivalryBannerInfo({
    required this.managerId,
    required this.opponentId,
    required this.opponentName,
    required this.wins,
    required this.losses,
    required this.ties,
    required this.games,
    required this.isUpcomingDuel,
    this.opponentAvatarUrl,
    this.avgPf,
    this.avgPa,
    this.lastMeetingWeek,
    this.lastMeetingYear,
    this.lastPf,
    this.lastPa,
    this.upcomingWeek,
  });

  final String managerId;
  final String opponentId;
  final String opponentName;
  final String? opponentAvatarUrl;
  final int wins;
  final int losses;
  final int ties;
  final int games;
  final double? avgPf;
  final double? avgPa;
  final int? lastMeetingWeek;
  final int? lastMeetingYear;
  final double? lastPf;
  final double? lastPa;

  /// Woche des offenen Matchups; nur bei [isUpcomingDuel].
  final int? upcomingWeek;
  final bool isUpcomingDuel;

  bool get hasHistory => games > 0;

  bool get hasLastMeeting =>
      lastMeetingWeek != null &&
      lastMeetingYear != null &&
      lastPf != null &&
      lastPa != null;

  String get opponentInitial {
    final trimmed = opponentName.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
}

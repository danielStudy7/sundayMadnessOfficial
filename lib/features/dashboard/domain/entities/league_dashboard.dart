import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_highlight.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/dashboard_season.dart';
import 'package:sunday_madness_official/features/dashboard/domain/entities/standing_row.dart';

/// Aggregat für das Liga-Dashboard einer gewählten Liga.
class LeagueDashboard {
  const LeagueDashboard({
    required this.leagueId,
    required this.seasons,
    required this.standings,
    this.selectedSeasonId,
    this.seasonYear,
    this.seasonComplete = false,
    this.allTimeTopScorer,
    this.goat,
    this.seasonChampion,
    this.seasonTopScorer,
  });

  /// Leeres Dashboard, wenn die Liga noch keine Saisons hat.
  const LeagueDashboard.empty(this.leagueId)
      : seasons = const <DashboardSeason>[],
        selectedSeasonId = null,
        seasonYear = null,
        seasonComplete = false,
        standings = const <StandingRow>[],
        allTimeTopScorer = null,
        goat = null,
        seasonChampion = null,
        seasonTopScorer = null;

  final String leagueId;

  /// Alle Saisons der Liga, neueste zuerst.
  final List<DashboardSeason> seasons;

  final String? selectedSeasonId;
  final int? seasonYear;
  final bool seasonComplete;
  final List<StandingRow> standings;

  /// Karriere-PPG aus `v_league_all_time_stats` (nur abgeschlossene Saisons).
  final DashboardHighlight? allTimeTopScorer;

  /// Platz 1 aus `v_league_goat_ranking` (nur abgeschlossene Saisons).
  final DashboardHighlight? goat;

  /// Champion der ausgewählten Saison.
  final DashboardHighlight? seasonChampion;

  /// Höchste Points-For in der ausgewählten Saison.
  final DashboardHighlight? seasonTopScorer;

  bool get hasSeason => selectedSeasonId != null || seasons.isNotEmpty;

  bool get isEmpty => seasons.isEmpty;
}

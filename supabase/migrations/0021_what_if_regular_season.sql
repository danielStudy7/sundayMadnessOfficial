-- =====================================================================
-- 0021_what_if_regular_season.sql  —  Was-wäre-wenn nur Regular Season
--
-- Playoff- und Consolation-Spiele verzerren echte Bilanz und
-- Alternativ-Spielpläne. Regular Season = final, nicht Playoff,
-- nicht Consolation (wie SeasonStandingsCalculator).
-- =====================================================================

create or replace view v_matchup_sides with (security_invoker = true) as
select season_id, week, is_playoff, home_manager_id as manager_id,
       away_manager_id as opponent_id, home_points as pf, away_points as pa,
       id as matchup_id, is_final, is_consolation
from matchups
union all
select season_id, week, is_playoff, away_manager_id, home_manager_id,
       away_points, home_points, id, is_final, is_consolation
from matchups;

create or replace view v_what_if_schedule with (security_invoker = true) as
select
  a.season_id,
  a.manager_id,
  b.manager_id                                as schedule_of,
  count(*)                                    as games,
  count(*) filter (where a.pf > opp.score)    as wins,
  count(*) filter (where a.pf < opp.score)    as losses,
  count(*) filter (where a.pf = opp.score)    as ties,
  round(count(*) filter (where a.pf > opp.score)::numeric
        / nullif(count(*) filter (where a.pf <> opp.score),0), 3) as win_pct
from v_matchup_sides a
join v_matchup_sides b
  on  b.season_id = a.season_id
  and b.week      = a.week
  and b.manager_id <> a.manager_id
join v_weekly_scores opp
  on  opp.season_id  = a.season_id
  and opp.week       = a.week
  and opp.manager_id = b.opponent_id
where a.is_final and b.is_final
  and not a.is_playoff and not b.is_playoff
  and not a.is_consolation and not b.is_consolation
  and b.opponent_id <> a.manager_id
group by a.season_id, a.manager_id, b.manager_id;

comment on view v_what_if_schedule is
  'Was-wäre-wenn-Bilanzen nur aus finalen Regular-Season-Matchups.';

create or replace view v_what_if_summary with (security_invoker = true) as
with actual as (
  select season_id, manager_id,
         count(*) filter (where pf > pa) as wins,
         count(*) filter (where pf < pa) as losses,
         count(*) filter (where pf = pa) as ties
  from v_matchup_sides
  where is_final and not is_playoff and not is_consolation
  group by season_id, manager_id
)
select
  a.season_id, a.manager_id,
  a.wins as actual_wins, a.losses as actual_losses, a.ties as actual_ties,
  max(w.wins)                     as best_case_wins,
  min(w.wins)                     as worst_case_wins,
  round(avg(w.wins),2)            as avg_wins_all_schedules,
  round(avg(w.wins) - a.wins, 2)  as wins_vs_average
from actual a
join v_what_if_schedule w
  on w.season_id = a.season_id and w.manager_id = a.manager_id
group by a.season_id, a.manager_id, a.wins, a.losses, a.ties;

comment on view v_what_if_summary is
  'Was-wäre-wenn-Zusammenfassung nur aus finalen Regular-Season-Matchups.';

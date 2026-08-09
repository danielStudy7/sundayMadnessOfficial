-- =====================================================================
-- 0013_pickem_pick_shares.sql  —  anonyme Tip-Verteilung je Duell
-- Neue Spalten ans Ende hängen (CREATE OR REPLACE darf Spalten nicht
-- umbenennen/umordnen).
-- =====================================================================

create or replace view v_pickem_week_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.is_final, m.home_points, m.away_points,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick,
  sw.pick_deadline_at,
  sw.closes_at,
  sw.closed_at,
  matchup_is_open(m.id) as picks_open,
  (select count(*)::int from pickem_picks p
    where p.matchup_id = m.id and p.predicted_winner_id = m.home_manager_id) as home_pick_count,
  (select count(*)::int from pickem_picks p
    where p.matchup_id = m.id and p.predicted_winner_id = m.away_manager_id) as away_pick_count
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
left join season_weeks sw on sw.season_id = m.season_id and sw.week = m.week;

create or replace view v_open_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick,
  sw.pick_deadline_at,
  sw.closes_at,
  sw.closed_at,
  matchup_is_open(m.id) as picks_open,
  (select count(*)::int from pickem_picks p
    where p.matchup_id = m.id and p.predicted_winner_id = m.home_manager_id) as home_pick_count,
  (select count(*)::int from pickem_picks p
    where p.matchup_id = m.id and p.predicted_winner_id = m.away_manager_id) as away_pick_count
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
left join season_weeks sw on sw.season_id = m.season_id and sw.week = m.week
where not m.is_final
  and not spieltag_is_closed(m.season_id, m.week)
  and (sw.pick_deadline_at is null or now() < sw.pick_deadline_at);

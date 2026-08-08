-- =====================================================================
-- 0003_views.sql  —  Auswertungs-Views für alle Features
-- security_invoker = true  -> RLS der Basistabellen greift für den Abfragenden.
-- =====================================================================

-- ---------- 1) All-Time-Basis ----------
create view v_all_time_stats with (security_invoker = true) as
select
  se.manager_id,
  m.display_name,
  count(distinct se.season_id)                         as seasons,
  sum(se.points_for)                                   as total_pf,
  sum(se.points_against)                               as total_pa,
  sum(se.wins)                                         as wins,
  sum(se.losses)                                       as losses,
  sum(se.ties)                                         as ties,
  sum(se.wins + se.losses + se.ties)                   as games,
  round(sum(se.points_for)
        / nullif(sum(se.wins+se.losses+se.ties),0), 2) as ppg,
  round(sum(se.points_against)
        / nullif(sum(se.wins+se.losses+se.ties),0), 2) as papg,
  round(sum(se.wins)::numeric
        / nullif(sum(se.wins+se.losses),0), 3)         as win_pct,
  count(*) filter (where se.made_playoffs)             as playoff_appearances
from season_entries se
join managers m on m.id = se.manager_id
group by se.manager_id, m.display_name;

-- ---------- 2) GOAT-Ranking (gewichtet, tunebar) ----------
create view v_goat_ranking with (security_invoker = true) as
with champs as (
  select champion_id as manager_id, count(*) as titles
  from seasons where champion_id is not null group by champion_id
)
select
  a.manager_id, a.display_name,
  coalesce(c.titles,0)         as championships,
  a.win_pct, a.ppg, a.playoff_appearances,
  round(
      coalesce(c.titles,0) * 40
    + a.playoff_appearances * 5
    + a.win_pct * 60
    + (a.ppg - (select avg(ppg) from v_all_time_stats)) * 2
  , 1)                         as goat_score
from v_all_time_stats a
left join champs c on c.manager_id = a.manager_id
order by goat_score desc;

-- ---------- 3) Trophy Room ----------
-- Keine gemeinsamen Joins seasons × season_entries — sonst multiplizieren
-- sich die Counts (z. B. 1 Titel × N Saisons = N Championships).
create view v_trophy_room with (security_invoker = true) as
select
  m.id as manager_id,
  m.display_name,
  (select count(*) from seasons s where s.champion_id = m.id)
    as championships,
  (select count(*) from seasons s where s.runner_up_id = m.id)
    as runner_ups,
  (select count(*) from seasons s where s.toilet_bowl_id = m.id)
    as toilet_bowls,
  (select count(*)
     from season_entries se
    where se.manager_id = m.id and se.regular_season_rank = 1)
    as regular_season_titles
from managers m;

-- ---------- 4) Head-to-Head + Rivalitäten ----------
create view v_matchup_sides with (security_invoker = true) as
select season_id, week, is_playoff, home_manager_id as manager_id,
       away_manager_id as opponent_id, home_points as pf, away_points as pa
from matchups
union all
select season_id, week, is_playoff, away_manager_id, home_manager_id,
       away_points, home_points
from matchups;

create view v_head_to_head with (security_invoker = true) as
select
  manager_id, opponent_id,
  count(*)                        as games,
  count(*) filter (where pf > pa) as wins,
  count(*) filter (where pf < pa) as losses,
  count(*) filter (where pf = pa) as ties,
  round(avg(pf),2)                as avg_pf,
  round(avg(pa),2)                as avg_pa,
  max(pf - pa)                    as biggest_win_margin
from v_matchup_sides
group by manager_id, opponent_id;

create view v_rivalries with (security_invoker = true) as
select
  least(manager_id, opponent_id)    as manager_a,
  greatest(manager_id, opponent_id) as manager_b,
  sum(games)/2                      as total_games,
  abs(sum(wins) - sum(losses))      as balance
from v_head_to_head
group by least(manager_id,opponent_id), greatest(manager_id,opponent_id)
having sum(games)/2 >= 5
order by total_games desc, balance asc;

-- ---------- 5) Luck Index (All-Play-Methode) ----------
create view v_weekly_scores with (security_invoker = true) as
select season_id, week, manager_id, pf as score from v_matchup_sides;

create view v_luck_index with (security_invoker = true) as
with allplay as (
  select a.season_id, a.week, a.manager_id,
         count(*) filter (where a.score > b.score) as beat,
         count(*) - 1                              as opponents
  from v_weekly_scores a
  join v_weekly_scores b
    on a.season_id = b.season_id and a.week = b.week
   and a.manager_id <> b.manager_id
  group by a.season_id, a.week, a.manager_id, a.score
),
expected as (
  select manager_id,
         sum(beat)::numeric / nullif(sum(opponents),0) as expected_win_pct
  from allplay group by manager_id
)
select
  s.manager_id, m.display_name,
  s.win_pct                               as actual_win_pct,
  round(e.expected_win_pct,3)             as expected_win_pct,
  round(s.win_pct - e.expected_win_pct,3) as luck
from v_all_time_stats s
join expected e on e.manager_id = s.manager_id
join managers m on m.id = s.manager_id
order by luck desc;

-- ---------- 6) Toilet Bowl ----------
create view v_toilet_bowl with (security_invoker = true) as
select
  m.id as manager_id, m.display_name,
  count(*) filter (where s.toilet_bowl_id = m.id
                      or se.final_rank = s.num_teams) as last_places,
  min(se.final_rank)                                  as best_finish,
  round(avg(se.final_rank),1)                         as avg_finish
from managers m
join season_entries se on se.manager_id = m.id
join seasons s         on s.id = se.season_id
group by m.id, m.display_name
order by last_places desc;

-- ---------- 7) Trade-Bewertung (je Seite) ----------
create view v_trade_evaluation with (security_invoker = true) as
select
  ti.trade_id, t.season_id, t.week,
  ti.to_manager_id              as manager_id,
  mgr.display_name,
  count(*)                      as players_received,
  round(sum(ti.points_after),2) as points_received
from trade_items ti
join trades   t   on t.id  = ti.trade_id
join managers mgr on mgr.id = ti.to_manager_id
group by ti.trade_id, t.season_id, t.week, ti.to_manager_id, mgr.display_name;

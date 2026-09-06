-- =====================================================================
-- 0020_all_time_completed_seasons.sql  —  All-Time nur abgeschlossene Saisons
--
-- Wie das GOAT-Ranking (0018) sollen All-Time-Werte erst nach Saisonende
-- einfließen. Sonst kippen PPG und Win-% nach Woche 1 stark.
--
-- Luck Index bleibt bewusst live: er vergleicht echte und All-Play-Win-%
-- inklusive laufender Saison und rechnet die Bilanz deshalb selbst,
-- nicht mehr über v_(league_)all_time_stats.
-- =====================================================================

create or replace view v_league_all_time_stats with (security_invoker = true) as
select
  s.league_id,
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
join seasons  s on s.id = se.season_id
join managers m on m.id = se.manager_id
where s.is_complete
group by s.league_id, se.manager_id, m.display_name;

comment on view v_league_all_time_stats is
  'Karriere-Werte je Liga aus abgeschlossenen Saisons (seasons.is_complete).';

create or replace view v_all_time_stats with (security_invoker = true) as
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
join seasons  s on s.id = se.season_id
join managers m on m.id = se.manager_id
where s.is_complete
group by se.manager_id, m.display_name;

comment on view v_all_time_stats is
  'Karriere-Werte über alle Ligen aus abgeschlossenen Saisons (seasons.is_complete).';

create or replace view v_league_luck_index with (security_invoker = true) as
with weekly as (
  select s.league_id, ws.season_id, ws.week, ws.manager_id, ws.score
  from v_weekly_scores ws
  join seasons s on s.id = ws.season_id
),
allplay as (
  select a.league_id, a.season_id, a.week, a.manager_id,
         count(*) filter (where a.score > b.score) as beat,
         count(*)                                  as opponents
  from weekly a
  join weekly b
    on  b.season_id = a.season_id
    and b.week      = a.week
    and b.manager_id <> a.manager_id
  group by a.league_id, a.season_id, a.week, a.manager_id, a.score
),
expected as (
  select league_id, manager_id,
         sum(beat)::numeric / nullif(sum(opponents),0) as expected_win_pct
  from allplay
  group by league_id, manager_id
),
actual as (
  select
    s.league_id,
    se.manager_id,
    m.display_name,
    round(sum(se.wins)::numeric
          / nullif(sum(se.wins+se.losses),0), 3) as win_pct
  from season_entries se
  join seasons  s on s.id = se.season_id
  join managers m on m.id = se.manager_id
  group by s.league_id, se.manager_id, m.display_name
)
select
  a.league_id,
  a.manager_id,
  a.display_name,
  a.win_pct                               as actual_win_pct,
  round(e.expected_win_pct,3)             as expected_win_pct,
  round(a.win_pct - e.expected_win_pct,3) as luck
from actual a
join expected e
  on e.league_id = a.league_id and e.manager_id = a.manager_id
order by a.league_id, luck desc;

comment on view v_league_luck_index is
  'Luck Index je Liga inkl. laufender Saison (nicht über All-Time-View).';

create or replace view v_luck_index with (security_invoker = true) as
with allplay as (
  select a.season_id, a.week, a.manager_id,
         count(*) filter (where a.score > b.score) as beat,
         count(*)                                  as opponents
  from v_weekly_scores a
  join v_weekly_scores b
    on  a.season_id = b.season_id
    and a.week      = b.week
    and a.manager_id <> b.manager_id
  group by a.season_id, a.week, a.manager_id, a.score
),
expected as (
  select manager_id,
         sum(beat)::numeric / nullif(sum(opponents),0) as expected_win_pct
  from allplay
  group by manager_id
),
actual as (
  select
    se.manager_id,
    m.display_name,
    round(sum(se.wins)::numeric
          / nullif(sum(se.wins+se.losses),0), 3) as win_pct
  from season_entries se
  join managers m on m.id = se.manager_id
  group by se.manager_id, m.display_name
)
select
  a.manager_id,
  a.display_name,
  a.win_pct                               as actual_win_pct,
  round(e.expected_win_pct,3)             as expected_win_pct,
  round(a.win_pct - e.expected_win_pct,3) as luck
from actual a
join expected e on e.manager_id = a.manager_id
order by luck desc;

comment on view v_luck_index is
  'Luck Index über alle Ligen inkl. laufender Saison (nicht über All-Time-View).';

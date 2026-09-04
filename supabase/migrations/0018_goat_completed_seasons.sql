-- =====================================================================
-- 0018_goat_completed_seasons.sql  —  GOAT nur aus abgeschlossenen Saisons
--
-- Das GOAT-Ranking ist eine All-Time-Bestenliste. Bisher lief es über
-- v_(league_)all_time_stats, das ausnahmslos alle season_entries summiert —
-- also auch die laufende Saison. Nach Woche 1 kippt der Score dadurch
-- massiv (Win-% 1.000 oder 0.000 bei einem einzigen Spiel) und die
-- Rangfolge wackelt jede Woche.
--
-- Deshalb zählen hier nur Saisons mit `seasons.is_complete = true`,
-- Titel eingeschlossen. Die laufende Saison fließt erst ein, wenn sie
-- abgeschlossen ist.
--
-- Bewusst unverändert bleiben v_all_time_stats, v_league_all_time_stats
-- und der Luck Index: die All-Time-Tabelle soll den aktuellen Stand
-- inklusive laufender Saison zeigen.
--
-- Manager, die ausschließlich in der laufenden Saison spielen, haben noch
-- keine abgeschlossene Saison und tauchen im GOAT-Ranking daher (noch)
-- nicht auf.
-- =====================================================================

-- ---------- 1) GOAT-Ranking je Liga ----------
create or replace view v_league_goat_ranking with (security_invoker = true) as
with completed as (
  select
    s.league_id,
    se.manager_id,
    m.display_name,
    se.wins,
    se.losses,
    se.ties,
    se.points_for,
    se.made_playoffs
  from season_entries se
  join seasons  s on s.id = se.season_id
  join managers m on m.id = se.manager_id
  where s.is_complete
),
base as (
  select
    league_id,
    manager_id,
    display_name,
    round(sum(points_for)
          / nullif(sum(wins+losses+ties),0), 2) as ppg,
    round(sum(wins)::numeric
          / nullif(sum(wins+losses),0), 3)      as win_pct,
    count(*) filter (where made_playoffs)       as playoff_appearances
  from completed
  group by league_id, manager_id, display_name
),
champs as (
  select s.league_id, s.champion_id as manager_id, count(*) as titles
  from seasons s
  where s.champion_id is not null
    and s.is_complete
  group by s.league_id, s.champion_id
),
league_avg as (
  select league_id, avg(ppg) as avg_ppg
  from base
  group by league_id
)
select
  a.league_id,
  a.manager_id,
  a.display_name,
  coalesce(c.titles,0)         as championships,
  a.win_pct, a.ppg, a.playoff_appearances,
  round(
      coalesce(c.titles,0) * 40
    + a.playoff_appearances * 5
    + a.win_pct * 60
    + (a.ppg - la.avg_ppg) * 2
  , 1)                         as goat_score
from base a
left join champs c
  on c.league_id = a.league_id and c.manager_id = a.manager_id
left join league_avg la on la.league_id = a.league_id
order by a.league_id, goat_score desc;

comment on view v_league_goat_ranking is
  'GOAT-Score je Liga aus abgeschlossenen Saisons (seasons.is_complete).';

-- ---------- 2) Globales GOAT-Ranking (Manager-Profil, alle Ligen) ----------
create or replace view v_goat_ranking with (security_invoker = true) as
with completed as (
  select
    se.manager_id,
    m.display_name,
    se.wins,
    se.losses,
    se.ties,
    se.points_for,
    se.made_playoffs
  from season_entries se
  join seasons  s on s.id = se.season_id
  join managers m on m.id = se.manager_id
  where s.is_complete
),
base as (
  select
    manager_id,
    display_name,
    round(sum(points_for)
          / nullif(sum(wins+losses+ties),0), 2) as ppg,
    round(sum(wins)::numeric
          / nullif(sum(wins+losses),0), 3)      as win_pct,
    count(*) filter (where made_playoffs)       as playoff_appearances
  from completed
  group by manager_id, display_name
),
champs as (
  select champion_id as manager_id, count(*) as titles
  from seasons
  where champion_id is not null and is_complete
  group by champion_id
)
select
  a.manager_id, a.display_name,
  coalesce(c.titles,0)         as championships,
  a.win_pct, a.ppg, a.playoff_appearances,
  round(
      coalesce(c.titles,0) * 40
    + a.playoff_appearances * 5
    + a.win_pct * 60
    + (a.ppg - (select avg(ppg) from base)) * 2
  , 1)                         as goat_score
from base a
left join champs c on c.manager_id = a.manager_id
order by goat_score desc;

comment on view v_goat_ranking is
  'GOAT-Score über alle Ligen aus abgeschlossenen Saisons (seasons.is_complete).';

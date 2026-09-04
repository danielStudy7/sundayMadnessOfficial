-- =====================================================================
-- 0017_league_scoped_stats.sql  —  Liga-genaue Auswertungs-Views
--
-- Die Views aus 0003 aggregieren pro Manager über ALLE Ligen hinweg. Die
-- Liga-Ansichten filterten bisher nur, WELCHE Manager angezeigt werden —
-- die Summen selbst blieben ligaübergreifend. Spielt ein Manager in mehr
-- als einer Liga, mischen sich fremde Saisons in Bilanz, PPG, GOAT-Score,
-- Luck Index und Rivalitäten.
--
-- Diese Migration legt dieselben Kennzahlen zusätzlich mit `league_id`
-- aus. Liga-Ansichten fragen mit `where league_id = ?` ab und brauchen
-- keine nachgelagerte Manager-Filterung mehr.
--
-- Die globalen Views aus 0003 bleiben bestehen: das Manager-Profil
-- (/manager/:id) hat keinen Liga-Kontext und zeigt weiterhin die
-- Gesamtkarriere über alle Ligen.
-- =====================================================================

-- ---------- 1) All-Time-Basis je Liga ----------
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
group by s.league_id, se.manager_id, m.display_name;

-- ---------- 2) GOAT-Ranking je Liga ----------
-- Der PPG-Bonus misst gegen den Ligadurchschnitt, nicht mehr gegen den
-- Durchschnitt aller Ligen — sonst hebt oder senkt ein fremdes Scoring-
-- Format den Score einer ganzen Liga.
create or replace view v_league_goat_ranking with (security_invoker = true) as
with champs as (
  select s.league_id, s.champion_id as manager_id, count(*) as titles
  from seasons s
  where s.champion_id is not null
  group by s.league_id, s.champion_id
),
league_avg as (
  select league_id, avg(ppg) as avg_ppg
  from v_league_all_time_stats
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
from v_league_all_time_stats a
left join champs c
  on c.league_id = a.league_id and c.manager_id = a.manager_id
left join league_avg la on la.league_id = a.league_id
order by a.league_id, goat_score desc;

-- ---------- 3) Head-to-Head je Liga ----------
create or replace view v_league_head_to_head with (security_invoker = true) as
select
  s.league_id,
  ms.manager_id,
  ms.opponent_id,
  count(*)                              as games,
  count(*) filter (where ms.pf > ms.pa) as wins,
  count(*) filter (where ms.pf < ms.pa) as losses,
  count(*) filter (where ms.pf = ms.pa) as ties,
  round(avg(ms.pf),2)                   as avg_pf,
  round(avg(ms.pa),2)                   as avg_pa,
  max(ms.pf - ms.pa)                    as biggest_win_margin
from v_matchup_sides ms
join seasons s on s.id = ms.season_id
where ms.is_final
group by s.league_id, ms.manager_id, ms.opponent_id;

-- ---------- 4) Rivalitäten je Liga ----------
-- Namen kommen direkt mit, damit die Clients keine zweite Abfrage zum
-- Auflösen der beiden Manager-IDs brauchen.
--
-- balance: jedes Paar liegt in v_league_head_to_head in beiden Richtungen
-- vor, und die Siege der einen Richtung sind die Niederlagen der anderen.
-- `abs(sum(wins) - sum(losses))` über beide Zeilen ergibt deshalb immer 0
-- (so in v_rivalries aus 0003). Gezählt wird nur die A-Perspektive.
create or replace view v_league_rivalries with (security_invoker = true) as
with pairs as (
  select
    league_id,
    least(manager_id, opponent_id)    as manager_a,
    greatest(manager_id, opponent_id) as manager_b,
    sum(games)/2                      as total_games,
    abs(sum(wins)   filter (where manager_id < opponent_id)
      - sum(losses) filter (where manager_id < opponent_id)) as balance
  from v_league_head_to_head
  group by league_id,
           least(manager_id, opponent_id),
           greatest(manager_id, opponent_id)
  having sum(games)/2 >= 5
)
select
  p.league_id,
  p.manager_a,
  p.manager_b,
  ma.display_name as manager_a_name,
  mb.display_name as manager_b_name,
  p.total_games,
  p.balance
from pairs p
join managers ma on ma.id = p.manager_a
join managers mb on mb.id = p.manager_b
order by p.league_id, p.total_games desc, p.balance asc;

-- ---------- 5) Luck Index je Liga (All-Play-Methode) ----------
-- All-Play vergleicht nur Wochen derselben Saison, also implizit schon
-- innerhalb einer Liga. Die reale Win-% kam bisher aber aus der globalen
-- All-Time-Basis — genau da entstand die Vermischung.
create or replace view v_league_luck_index with (security_invoker = true) as
with weekly as (
  select s.league_id, ws.season_id, ws.week, ws.manager_id, ws.score
  from v_weekly_scores ws
  join seasons s on s.id = ws.season_id
),
-- opponents: der Join schließt den Manager selbst bereits aus, jede
-- Gruppenzeile ist also genau ein Gegner. Das `- 1` aus v_luck_index
-- (0003) zog einen Gegner zu viel ab und hat die erwartete Win-% um
-- (N-1)/(N-2) aufgebläht — dadurch sah jeder Manager unglücklich aus.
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
)
select
  s.league_id,
  s.manager_id,
  s.display_name,
  s.win_pct                               as actual_win_pct,
  round(e.expected_win_pct,3)             as expected_win_pct,
  round(s.win_pct - e.expected_win_pct,3) as luck
from v_league_all_time_stats s
join expected e
  on e.league_id = s.league_id and e.manager_id = s.manager_id
order by s.league_id, luck desc;

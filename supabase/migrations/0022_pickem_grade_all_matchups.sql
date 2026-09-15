-- =====================================================================
-- 0022_pickem_grade_all_matchups.sql
--
-- Pick'em-Auswertung zählt jedes finale Duell, nicht nur abgegebene
-- Tipps. Wer 1 von 7 Spielen tippt, wird 1/7 (bzw. 0/7) gewertet.
-- Nicht getippte Spiele mit Sieger zählen als falsch. Unentschieden
-- bleiben neutral.
-- =====================================================================

create or replace view v_pickem_results with (security_invoker = true) as
select
  p.id as pick_id,
  m.id as matchup_id,
  m.season_id,
  m.week,
  se.manager_id,
  p.predicted_winner_id,
  case
    when m.home_points > m.away_points then m.home_manager_id
    when m.away_points > m.home_points then m.away_manager_id
  end as actual_winner_id,
  case
    when m.home_points = m.away_points then null
    when p.predicted_winner_id is null then false
    when p.predicted_winner_id = case
           when m.home_points > m.away_points then m.home_manager_id
           else m.away_manager_id
         end then true
    else false
  end as is_correct
from matchups m
join (
  select season_id, manager_id from season_entries
  union
  select mu.season_id, p.manager_id
  from pickem_picks p
  join matchups mu on mu.id = p.matchup_id
) se on se.season_id = m.season_id
left join pickem_picks p
  on p.matchup_id = m.id and p.manager_id = se.manager_id
where m.is_final;

create or replace view v_pickem_standings with (security_invoker = true) as
select
  r.season_id,
  r.manager_id,
  mg.display_name,
  count(*) as picks_graded,
  count(*) filter (where r.is_correct) as correct,
  round(
    100.0 * count(*) filter (where r.is_correct) / nullif(count(*), 0),
    1
  ) as accuracy_pct
from v_pickem_results r
join managers mg on mg.id = r.manager_id
where exists (
  select 1
  from pickem_picks p
  join matchups m on m.id = p.matchup_id
  where p.manager_id = r.manager_id
    and m.season_id = r.season_id
)
group by r.season_id, r.manager_id, mg.display_name;

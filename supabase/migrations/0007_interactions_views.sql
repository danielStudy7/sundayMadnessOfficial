-- =====================================================================
-- 0007_interactions_views.sql  —  Views für die Interaktions-Features
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0) Basis-Views um is_final erweitern
--    Geplante Matchups (is_final = false) dürfen Statistiken nicht verfälschen.
-- ---------------------------------------------------------------------
create or replace view v_matchup_sides with (security_invoker = true) as
select season_id, week, is_playoff, home_manager_id as manager_id,
       away_manager_id as opponent_id, home_points as pf, away_points as pa,
       id as matchup_id, is_final
from matchups
union all
select season_id, week, is_playoff, away_manager_id, home_manager_id,
       away_points, home_points, id, is_final
from matchups;

create or replace view v_weekly_scores with (security_invoker = true) as
select season_id, week, manager_id, pf as score
from v_matchup_sides where is_final;

create or replace view v_head_to_head with (security_invoker = true) as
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
where is_final
group by manager_id, opponent_id;

-- ---------------------------------------------------------------------
-- 1) Trade-Tribunal
--    WICHTIG: v_trade_sides_blind enthält bewusst KEINE Punkte —
--    die Abstimmung soll unbeeinflusst sein. Die Auflösung mit
--    points_after kommt weiterhin aus v_trade_evaluation.
-- ---------------------------------------------------------------------
create view v_trade_sides_blind with (security_invoker = true) as
select
  ti.trade_id,
  t.season_id,
  ti.to_manager_id as manager_id,
  m.display_name,
  count(*)         as players_received,
  jsonb_agg(jsonb_build_object(
    'name', p.name, 'position', p.position, 'nfl_team', p.nfl_team
  ) order by p.name) as players
from trade_items ti
join trades      t on t.id = ti.trade_id
join managers    m on m.id = ti.to_manager_id
join nfl_players p on p.id = ti.player_id
group by ti.trade_id, t.season_id, ti.to_manager_id, m.display_name;

-- Stimmenverteilung je Trade (null = "fairer Deal")
create view v_trade_vote_breakdown with (security_invoker = true) as
select
  tv.trade_id,
  tv.winner_manager_id,
  coalesce(m.display_name, 'Fairer Deal') as label,
  count(*)                                as votes,
  round(100.0 * count(*)
        / sum(count(*)) over (partition by tv.trade_id), 1) as pct
from trade_votes tv
left join managers m on m.id = tv.winner_manager_id
group by tv.trade_id, tv.winner_manager_id, m.display_name;

create view v_trade_vote_summary with (security_invoker = true) as
select
  t.id as trade_id,
  t.season_id,
  count(tv.*)                                                as total_votes,
  count(tv.*) filter (where tv.winner_manager_id is null)     as votes_fair,
  bool_or(tv.voter_manager_id = current_manager_id())         as has_voted
from trades t
left join trade_votes tv on tv.trade_id = t.id
group by t.id, t.season_id;

-- ---------------------------------------------------------------------
-- 2) Was-wäre-wenn: Bilanz mit dem Spielplan eines anderen Managers
--    Wochen, in denen der Plangeber gegen den Manager selbst spielte,
--    werden übersprungen.
-- ---------------------------------------------------------------------
create view v_what_if_schedule with (security_invoker = true) as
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
  and b.opponent_id <> a.manager_id
group by a.season_id, a.manager_id, b.manager_id;

-- Zusammenfassung: echte Bilanz vs. bester/schlechtester Alternativ-Spielplan
create view v_what_if_summary with (security_invoker = true) as
with actual as (
  select season_id, manager_id,
         count(*) filter (where pf > pa) as wins,
         count(*) filter (where pf < pa) as losses,
         count(*) filter (where pf = pa) as ties
  from v_matchup_sides where is_final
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

-- ---------------------------------------------------------------------
-- 3) Pick'em — Wochentipps
-- ---------------------------------------------------------------------
create view v_pickem_results with (security_invoker = true) as
select
  p.id as pick_id, p.matchup_id, m.season_id, m.week,
  p.manager_id, p.predicted_winner_id,
  case
    when m.home_points > m.away_points then m.home_manager_id
    when m.away_points > m.home_points then m.away_manager_id
  end as actual_winner_id,
  case
    when m.home_points = m.away_points then null            -- Unentschieden: neutral
    when p.predicted_winner_id = case
           when m.home_points > m.away_points then m.home_manager_id
           else m.away_manager_id end then true
    else false
  end as is_correct
from pickem_picks p
join matchups m on m.id = p.matchup_id
where m.is_final;

create view v_pickem_standings with (security_invoker = true) as
select
  r.season_id,
  r.manager_id,
  mg.display_name,
  count(*) filter (where r.is_correct is not null)  as picks_graded,
  count(*) filter (where r.is_correct)              as correct,
  round(100.0 * count(*) filter (where r.is_correct)
        / nullif(count(*) filter (where r.is_correct is not null),0), 1) as accuracy_pct
from v_pickem_results r
join managers mg on mg.id = r.manager_id
group by r.season_id, r.manager_id, mg.display_name;

-- Offene Matchups inkl. Info, ob der aktuelle User schon getippt hat
create view v_open_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
where not m.is_final;

-- ---------------------------------------------------------------------
-- 4) Rivalen-Banner — anstehendes Duell + Historie
-- ---------------------------------------------------------------------
create view v_rivalry_banner with (security_invoker = true) as
select
  o.matchup_id, o.season_id, o.league_id, o.week,
  side.manager_id, side.opponent_id,
  mg.display_name  as manager_name,
  og.display_name  as opponent_name,
  coalesce(h.games,0)  as h2h_games,
  coalesce(h.wins,0)   as h2h_wins,
  coalesce(h.losses,0) as h2h_losses,
  coalesce(h.ties,0)   as h2h_ties,
  h.avg_pf, h.avg_pa,
  last.week    as last_meeting_week,
  last.year    as last_meeting_year,
  last.pf      as last_pf,
  last.pa      as last_pa
from v_open_matchups o
cross join lateral (
  values (o.home_manager_id, o.away_manager_id),
         (o.away_manager_id, o.home_manager_id)
) as side(manager_id, opponent_id)
join managers mg on mg.id = side.manager_id
join managers og on og.id = side.opponent_id
left join v_head_to_head h
  on h.manager_id = side.manager_id and h.opponent_id = side.opponent_id
left join lateral (
  select ms.week, ms.pf, ms.pa, sn.year
  from v_matchup_sides ms
  join seasons sn on sn.id = ms.season_id
  where ms.is_final
    and ms.manager_id  = side.manager_id
    and ms.opponent_id = side.opponent_id
  order by sn.year desc, ms.week desc
  limit 1
) last on true;

-- ---------------------------------------------------------------------
-- 5) Zufällige Fakten
-- ---------------------------------------------------------------------
create view v_league_facts with (security_invoker = true) as
-- Höchster Wochen-Score
select s.league_id, 'weekly_high' as category, m.id as manager_id, s.year,
       m.display_name || ' hält den Wochenrekord: ' || ws.score
         || ' Punkte in Woche ' || ws.week || ' (' || s.year || ').' as fact
from v_weekly_scores ws
join seasons  s on s.id = ws.season_id
join managers m on m.id = ws.manager_id
where ws.score = (select max(w2.score) from v_weekly_scores w2
                  join seasons s2 on s2.id = w2.season_id
                  where s2.league_id = s.league_id)

union all
-- Höchster Sieg-Abstand
select s.league_id, 'blowout', m.id, s.year,
       m.display_name || ' gewann in Woche ' || ms.week || ' ' || s.year
         || ' mit ' || round(ms.pf - ms.pa,2) || ' Punkten Vorsprung – Ligarekord.'
from v_matchup_sides ms
join seasons  s on s.id = ms.season_id
join managers m on m.id = ms.manager_id
where ms.is_final
  and ms.pf - ms.pa = (select max(m2.pf - m2.pa) from v_matchup_sides m2
                       join seasons s2 on s2.id = m2.season_id
                       where s2.league_id = s.league_id and m2.is_final)

union all
-- Knappstes Spiel
select s.league_id, 'nailbiter', m.id, s.year,
       'Nur ' || round(ms.pf - ms.pa,2) || ' Punkte trennten ' || m.display_name
         || ' vom Gegner in Woche ' || ms.week || ' ' || s.year || '.'
from v_matchup_sides ms
join seasons  s on s.id = ms.season_id
join managers m on m.id = ms.manager_id
where ms.is_final and ms.pf > ms.pa
  and ms.pf - ms.pa = (select min(m2.pf - m2.pa) from v_matchup_sides m2
                       join seasons s2 on s2.id = m2.season_id
                       where s2.league_id = s.league_id and m2.is_final and m2.pf > m2.pa)

union all
-- Beste Saison nach Punkten
select s.league_id, 'season_high', m.id, s.year,
       m.display_name || ' sammelte ' || se.points_for || ' Punkte in ' || s.year
         || ' – die stärkste Saison der Ligageschichte.'
from season_entries se
join seasons  s on s.id = se.season_id
join managers m on m.id = se.manager_id
where se.points_for = (select max(se2.points_for) from season_entries se2
                       join seasons s2 on s2.id = se2.season_id
                       where s2.league_id = s.league_id)

union all
-- Titelsammler
select s.league_id, 'titles', m.id, null,
       m.display_name || ' führt die Titelwertung mit '
         || count(*) || ' Championship(s) an.'
from seasons s
join managers m on m.id = s.champion_id
group by s.league_id, m.id, m.display_name
having count(*) = (select max(c) from (
        select count(*) c from seasons s3
        where s3.league_id = s.league_id and s3.champion_id is not null
        group by s3.champion_id) x)

union all
-- Sacko-Abo
select s.league_id, 'sacko', m.id, null,
       m.display_name || ' war schon ' || count(*) || '-mal Sacko. Respekt.'
from seasons s
join managers m on m.id = s.toilet_bowl_id
group by s.league_id, m.id, m.display_name
having count(*) >= 2;

-- Ein zufälliger Fakt für die gewählte Liga
create or replace function random_league_fact(lid uuid)
returns table (category text, fact text, manager_id uuid, year int)
language sql stable security invoker set search_path = public as $$
  select f.category, f.fact, f.manager_id, f.year
  from v_league_facts f
  where f.league_id = lid
  order by random()
  limit 1;
$$;

-- ---------------------------------------------------------------------
-- 6) Feed inkl. Reaktions- und Kommentarzähler
-- ---------------------------------------------------------------------
create view v_feed with (security_invoker = true) as
select
  fi.id, fi.league_id, fi.season_id, fi.type, fi.title, fi.body,
  fi.image_url, fi.meta, fi.ref_id, fi.created_at,
  fi.actor_manager_id,
  m.display_name as actor_name,
  m.avatar_url   as actor_avatar,
  (select count(*) from feed_reactions r where r.feed_item_id = fi.id) as reaction_count,
  (select count(*) from feed_comments  c where c.feed_item_id = fi.id) as comment_count,
  (select jsonb_object_agg(t.emoji, t.n) from (
      select r.emoji, count(*) n from feed_reactions r
      where r.feed_item_id = fi.id group by r.emoji) t)                as reactions,
  exists (select 1 from feed_reactions r
          where r.feed_item_id = fi.id and r.manager_id = current_manager_id()) as reacted_by_me
from feed_items fi
left join managers m on m.id = fi.actor_manager_id;

create view v_feed_comments with (security_invoker = true) as
select c.id, c.feed_item_id, c.manager_id, m.display_name, m.avatar_url,
       c.body, c.created_at
from feed_comments c
join managers m on m.id = c.manager_id
order by c.created_at;

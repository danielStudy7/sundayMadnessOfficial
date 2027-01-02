-- =====================================================================
-- 0023_league_facts_titles.sql
-- Titel-Fakt nur bei mindestens zwei Championships.
-- Ein einzelner Titel macht noch keinen Rekordmeister.
-- =====================================================================

create or replace view v_league_facts with (security_invoker = true) as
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
-- Titelsammler: erst ab zwei Titeln, sonst wäre jeder Einzeltitel-Champion dabei.
select s.league_id, 'titles', m.id, null,
       m.display_name || ' ist Rekordmeister mit '
         || count(*) || ' Titeln.'
from seasons s
join managers m on m.id = s.champion_id
where s.is_complete
  and s.champion_id is not null
group by s.league_id, m.id, m.display_name
having count(*) >= 2
   and count(*) = (select max(c) from (
        select count(*) c from seasons s3
        where s3.league_id = s.league_id
          and s3.champion_id is not null
          and s3.is_complete
        group by s3.champion_id) x)

union all
-- Sacko-Abo
select s.league_id, 'sacko', m.id, null,
       m.display_name || ' war schon ' || count(*) || '-mal Sacko. Respekt.'
from seasons s
join managers m on m.id = s.toilet_bowl_id
group by s.league_id, m.id, m.display_name
having count(*) >= 2;

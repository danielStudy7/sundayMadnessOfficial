-- =====================================================================
-- 0019_rivalries_from_first_game.sql  —  Rivalität ab dem ersten Spiel
--
-- v_rivalries und v_league_rivalries forderten bisher mindestens fünf
-- gemeinsame Spiele. Eine Rivalität soll schon nach dem ersten
-- abgeschlossenen Matchup zwischen zwei Managern erscheinen.
-- =====================================================================

create or replace view v_rivalries with (security_invoker = true) as
select
  least(manager_id, opponent_id)    as manager_a,
  greatest(manager_id, opponent_id) as manager_b,
  sum(games)/2                      as total_games,
  abs(sum(wins) - sum(losses))      as balance
from v_head_to_head
group by least(manager_id,opponent_id), greatest(manager_id,opponent_id)
having sum(games)/2 >= 1
order by total_games desc, balance asc;

comment on view v_rivalries is
  'Manager-Paare mit mindestens einem gemeinsamen Spiel (alle Ligen).';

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
  having sum(games)/2 >= 1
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

comment on view v_league_rivalries is
  'Manager-Paare je Liga mit mindestens einem gemeinsamen Spiel.';

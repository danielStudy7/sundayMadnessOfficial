-- =====================================================================
-- 0009_fix_trophy_room.sql
-- v_trophy_room: JOIN seasons × season_entries hat Counts multipliziert
-- (1 Championship × N season_entries → N Championships).
-- =====================================================================

create or replace view v_trophy_room with (security_invoker = true) as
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

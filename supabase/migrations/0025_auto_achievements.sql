-- =====================================================================
-- 0025_auto_achievements.sql
-- Automatische Achievement-Vergabe aus Ergebnissen.
-- Saison-Badges erst bei seasons.is_complete.
-- =====================================================================

delete from manager_achievements a
using manager_achievements b
where a.id > b.id
  and a.manager_id = b.manager_id
  and a.achievement_id = b.achievement_id
  and coalesce(a.season_id, '00000000-0000-0000-0000-000000000000')
    = coalesce(b.season_id, '00000000-0000-0000-0000-000000000000');

create unique index if not exists manager_achievements_unique_award
  on manager_achievements (
    manager_id,
    achievement_id,
    (coalesce(season_id, '00000000-0000-0000-0000-000000000000'))
  );

create or replace function achievement_id_for(p_code text)
returns uuid
language sql
stable
as $$
  select id from achievements where code = p_code;
$$;

create or replace function insert_auto_achievement(
  p_manager_id uuid,
  p_code text,
  p_season_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  aid uuid;
begin
  if p_manager_id is null then
    return;
  end if;
  aid := achievement_id_for(p_code);
  if aid is null then
    return;
  end if;

  insert into manager_achievements (manager_id, achievement_id, season_id, meta)
  values (
    p_manager_id,
    aid,
    p_season_id,
    jsonb_build_object('auto', true)
  )
  on conflict do nothing;
end;
$$;

create or replace function award_season_achievements(p_season_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  rec seasons%rowtype;
  checkpoint int;
  half int;
  max_score numeric;
  max_luck numeric;
  mid uuid;
begin
  select * into rec from seasons where id = p_season_id;
  if rec.id is null or rec.is_complete is not true then
    return;
  end if;

  -- Auto-Saisonbadges neu berechnen, damit frühe Trigger keine falschen
  -- Gewinner festschreiben.
  delete from manager_achievements ma
  using achievements a
  where ma.achievement_id = a.id
    and ma.season_id = rec.id
    and coalesce(ma.meta->>'auto', 'false') = 'true'
    and a.code in (
      'champion', 'sacko', 'perfect_regular', 'highest_week',
      'lucky_devil', 'comeback_king'
    );

  if rec.champion_id is not null then
    perform insert_auto_achievement(rec.champion_id, 'champion', rec.id);
  end if;
  for mid in
    select se.manager_id
    from season_entries se
    where se.season_id = rec.id and se.final_rank = 1
  loop
    perform insert_auto_achievement(mid, 'champion', rec.id);
  end loop;

  if rec.toilet_bowl_id is not null then
    perform insert_auto_achievement(rec.toilet_bowl_id, 'sacko', rec.id);
  end if;
  for mid in
    select se.manager_id
    from season_entries se
    where se.season_id = rec.id
      and rec.num_teams is not null
      and se.final_rank = rec.num_teams
  loop
    perform insert_auto_achievement(mid, 'sacko', rec.id);
  end loop;

  for mid in
    select se.manager_id
    from season_entries se
    where se.season_id = rec.id
      and se.losses = 0
      and rec.regular_season_games is not null
      and (se.wins + se.losses + se.ties) >= rec.regular_season_games
  loop
    perform insert_auto_achievement(mid, 'perfect_regular', rec.id);
  end loop;

  select max(score) into max_score
  from (
    select home_points as score from matchups
    where season_id = rec.id and is_final
    union all
    select away_points from matchups
    where season_id = rec.id and is_final
  ) scores;

  if max_score is not null then
    for mid in
      select m.home_manager_id
      from matchups m
      where m.season_id = rec.id and m.is_final and m.home_points = max_score
      union
      select m.away_manager_id
      from matchups m
      where m.season_id = rec.id and m.is_final and m.away_points = max_score
    loop
      perform insert_auto_achievement(mid, 'highest_week', rec.id);
    end loop;
  end if;

  with weekly as (
    select week, home_manager_id as manager_id, home_points as score
    from matchups
    where season_id = rec.id and is_final and not is_playoff and not is_consolation
    union all
    select week, away_manager_id, away_points
    from matchups
    where season_id = rec.id and is_final and not is_playoff and not is_consolation
  ),
  allplay as (
    select a.manager_id,
           count(*) filter (where a.score > b.score) as beat,
           count(*) as opponents
    from weekly a
    join weekly b
      on b.week = a.week and b.manager_id <> a.manager_id
    group by a.manager_id
  ),
  luck as (
    select
      se.manager_id,
      (se.wins::numeric / nullif(se.wins + se.losses, 0))
        - (ap.beat::numeric / nullif(ap.opponents, 0)) as luck
    from season_entries se
    join allplay ap on ap.manager_id = se.manager_id
    where se.season_id = rec.id
  )
  select max(luck) into max_luck from luck;

  if max_luck is not null then
    for mid in
      with weekly as (
        select week, home_manager_id as manager_id, home_points as score
        from matchups
        where season_id = rec.id and is_final and not is_playoff and not is_consolation
        union all
        select week, away_manager_id, away_points
        from matchups
        where season_id = rec.id and is_final and not is_playoff and not is_consolation
      ),
      allplay as (
        select a.manager_id,
               count(*) filter (where a.score > b.score) as beat,
               count(*) as opponents
        from weekly a
        join weekly b
          on b.week = a.week and b.manager_id <> a.manager_id
        group by a.manager_id
      )
      select se.manager_id
      from season_entries se
      join allplay ap on ap.manager_id = se.manager_id
      where se.season_id = rec.id
        and (
          (se.wins::numeric / nullif(se.wins + se.losses, 0))
            - (ap.beat::numeric / nullif(ap.opponents, 0))
        ) = max_luck
    loop
      perform insert_auto_achievement(mid, 'lucky_devil', rec.id);
    end loop;
  end if;

  if rec.regular_season_games is not null and rec.regular_season_games > 0 then
    checkpoint := greatest(1, ceil(rec.regular_season_games / 3.0)::int);

    with weekly as (
      select manager_id,
             sum(case when pf > pa then 1 else 0 end) as wins,
             sum(pf) as points_for
      from (
        select home_manager_id as manager_id, home_points as pf, away_points as pa
        from matchups
        where season_id = rec.id
          and is_final and not is_playoff and not is_consolation
          and week <= checkpoint
        union all
        select away_manager_id, away_points, home_points
        from matchups
        where season_id = rec.id
          and is_final and not is_playoff and not is_consolation
          and week <= checkpoint
      ) sides
      group by manager_id
    ),
    ranked as (
      select manager_id,
             row_number() over (order by wins desc, points_for desc) as rank,
             count(*) over () as n
      from weekly
    )
    select ceil(max(n) / 2.0)::int into half from ranked;

    if half is not null then
      for mid in
        with weekly as (
          select manager_id,
                 sum(case when pf > pa then 1 else 0 end) as wins,
                 sum(pf) as points_for
          from (
            select home_manager_id as manager_id, home_points as pf, away_points as pa
            from matchups
            where season_id = rec.id
              and is_final and not is_playoff and not is_consolation
              and week <= checkpoint
            union all
            select away_manager_id, away_points, home_points
            from matchups
            where season_id = rec.id
              and is_final and not is_playoff and not is_consolation
              and week <= checkpoint
          ) sides
          group by manager_id
        ),
        ranked as (
          select manager_id,
                 row_number() over (order by wins desc, points_for desc) as rank,
                 count(*) over () as n
          from weekly
        )
        select se.manager_id
        from season_entries se
        join ranked bottom on bottom.manager_id = se.manager_id
        where se.season_id = rec.id
          and se.made_playoffs
          and bottom.rank > (bottom.n - half)
      loop
        perform insert_auto_achievement(mid, 'comeback_king', rec.id);
      end loop;
    end if;
  end if;
end;
$$;

create or replace function award_career_achievements(p_league_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  max_score numeric;
  mid uuid;
begin
  select max(goat_score) into max_score
  from v_league_goat_ranking
  where league_id = p_league_id;

  -- Auto-GOAT entfernen, wenn der Manager in keiner Liga mehr Platz 1 ist.
  delete from manager_achievements ma
  using achievements a, league_members lm
  where ma.achievement_id = a.id
    and a.code = 'goat'
    and coalesce(ma.meta->>'auto', 'false') = 'true'
    and ma.season_id is null
    and lm.manager_id = ma.manager_id
    and lm.league_id = p_league_id
    and not exists (
      select 1
      from league_members lm2
      join v_league_goat_ranking g
        on g.league_id = lm2.league_id
       and g.manager_id = lm2.manager_id
      where lm2.manager_id = ma.manager_id
        and g.goat_score = (
          select max(g2.goat_score)
          from v_league_goat_ranking g2
          where g2.league_id = lm2.league_id
        )
    );

  if max_score is not null then
    for mid in
      select manager_id
      from v_league_goat_ranking
      where league_id = p_league_id
        and goat_score = max_score
    loop
      perform insert_auto_achievement(mid, 'goat', null);
    end loop;
  end if;

  for mid in
    select stats.manager_id
    from (
      select
        lm.manager_id,
        count(*) filter (where s.champion_id = lm.manager_id) as titles,
        count(*) filter (where s.runner_up_id = lm.manager_id) as runner_ups
      from league_members lm
      join seasons s on s.league_id = lm.league_id and s.is_complete
      where lm.league_id = p_league_id
      group by lm.manager_id
    ) stats
    where stats.runner_ups >= 2
      and stats.titles = 0
  loop
    perform insert_auto_achievement(mid, 'bridesmaid', null);
  end loop;
end;
$$;

create or replace function award_auto_achievements(p_season_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  lid uuid;
begin
  perform award_season_achievements(p_season_id);
  select league_id into lid from seasons where id = p_season_id;
  if lid is not null then
    perform award_career_achievements(lid);
  end if;
end;
$$;

create or replace function trg_award_achievements_on_season()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_complete then
    perform award_auto_achievements(new.id);
  end if;
  return new;
end;
$$;

drop trigger if exists t_award_achievements_on_season on seasons;
create trigger t_award_achievements_on_season
  after insert or update of is_complete, champion_id, runner_up_id, toilet_bowl_id
  on seasons
  for each row execute function trg_award_achievements_on_season();

create or replace function trg_award_achievements_on_matchup()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  complete boolean;
begin
  if new.is_final then
    select is_complete into complete from seasons where id = new.season_id;
    if complete then
      perform award_auto_achievements(new.season_id);
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists t_award_achievements_on_matchup on matchups;
create trigger t_award_achievements_on_matchup
  after insert or update of is_final, home_points, away_points
  on matchups
  for each row execute function trg_award_achievements_on_matchup();

create or replace function trg_award_achievements_on_entry()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  complete boolean;
begin
  select is_complete into complete from seasons where id = new.season_id;
  if complete then
    perform award_auto_achievements(new.season_id);
  end if;
  return new;
end;
$$;

drop trigger if exists t_award_achievements_on_entry on season_entries;
create trigger t_award_achievements_on_entry
  after insert or update of wins, losses, ties, final_rank, made_playoffs
  on season_entries
  for each row execute function trg_award_achievements_on_entry();

do $$
declare
  rec record;
begin
  for rec in select id from seasons where is_complete loop
    perform award_auto_achievements(rec.id);
  end loop;
end;
$$;

revoke all on function achievement_id_for(text) from public, anon, authenticated;
revoke all on function insert_auto_achievement(uuid, text, uuid) from public, anon, authenticated;
revoke all on function award_season_achievements(uuid) from public, anon, authenticated;
revoke all on function award_career_achievements(uuid) from public, anon, authenticated;
revoke all on function award_auto_achievements(uuid) from public, anon, authenticated;
revoke all on function trg_award_achievements_on_season() from public, anon, authenticated;
revoke all on function trg_award_achievements_on_matchup() from public, anon, authenticated;
revoke all on function trg_award_achievements_on_entry() from public, anon, authenticated;
grant execute on function award_auto_achievements(uuid) to service_role;

-- =====================================================================
-- 0024_pickem_week_defaults.sql
-- Neue Spieltage erhalten automatisch den aktuellen Liga-Standard.
-- Bestehende season_weeks-Zeilen bleiben unverändert.
-- =====================================================================

create or replace function next_iso_dow_at(
  p_dow int,
  p_time time,
  p_from timestamptz default now()
)
returns timestamptz
language plpgsql
stable
as $$
declare
  local_ts timestamp;
  candidate timestamp;
  delta int;
begin
  local_ts := timezone('Europe/Berlin', p_from);
  candidate := date_trunc('day', local_ts)
    + make_interval(
        hours => extract(hour from p_time)::int,
        mins => extract(minute from p_time)::int
      );
  delta := (p_dow - extract(isodow from candidate)::int) % 7;
  if delta < 0 then
    delta := delta + 7;
  end if;
  if delta = 0 and candidate <= local_ts then
    delta := 7;
  end if;
  candidate := candidate + make_interval(days => delta);
  return candidate at time zone 'Europe/Berlin';
end;
$$;

create or replace function ensure_season_week_defaults(
  p_season_id uuid,
  p_week int
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  lid uuid;
  pick_dow int;
  pick_time time;
  close_dow int;
  close_time time;
  pick_at timestamptz;
  close_at timestamptz;
begin
  if exists (
    select 1 from season_weeks
    where season_id = p_season_id and week = p_week
  ) then
    return;
  end if;

  select s.league_id into lid from seasons s where s.id = p_season_id;
  if lid is null then
    return;
  end if;

  -- Abgeschlossene Saisons brauchen keine neuen Tip-Fristen.
  if exists (
    select 1 from seasons s where s.id = p_season_id and s.is_complete
  ) then
    return;
  end if;

  select
    pickem_pick_deadline_dow,
    pickem_pick_deadline_time,
    pickem_close_dow,
    pickem_close_time
  into pick_dow, pick_time, close_dow, close_time
  from leagues
  where id = lid;

  pick_at := next_iso_dow_at(coalesce(pick_dow, 4), coalesce(pick_time, time '23:59'));
  close_at := next_iso_dow_at(
    coalesce(close_dow, 2),
    coalesce(close_time, time '09:00'),
    pick_at
  );

  insert into season_weeks (season_id, week, pick_deadline_at, closes_at)
  values (p_season_id, p_week, pick_at, close_at)
  on conflict (season_id, week) do nothing;
end;
$$;

create or replace function trg_matchup_season_week_defaults()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  perform ensure_season_week_defaults(new.season_id, new.week);
  return new;
end;
$$;

drop trigger if exists t_matchup_season_week_defaults on matchups;
create trigger t_matchup_season_week_defaults
  after insert on matchups
  for each row execute function trg_matchup_season_week_defaults();

revoke all on function next_iso_dow_at(int, time, timestamptz) from public, anon, authenticated;
revoke all on function ensure_season_week_defaults(uuid, int) from public, anon, authenticated;
revoke all on function trg_matchup_season_week_defaults() from public, anon, authenticated;
grant execute on function ensure_season_week_defaults(uuid, int) to service_role;

-- Bestehende Spieltage ohne Config einmalig mit dem aktuellen Default füllen.
do $$
declare
  rec record;
begin
  for rec in
    select distinct m.season_id, m.week
    from matchups m
    where not exists (
      select 1 from season_weeks sw
      where sw.season_id = m.season_id and sw.week = m.week
    )
  loop
    perform ensure_season_week_defaults(rec.season_id, rec.week);
  end loop;
end;
$$;

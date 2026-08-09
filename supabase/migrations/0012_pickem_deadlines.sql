-- =====================================================================
-- 0012_pickem_deadlines.sql  —  Tip-Fristen & Spieltag-Abschluss
-- Liga-Standards (DoW + Uhrzeit) + absolute Overrides je Spieltag
-- =====================================================================

-- ISO-Wochentag: 1 = Montag … 7 = Sonntag
-- Defaults: Tipps Do 23:59, Abschluss Di 09:00
alter table leagues
  add column if not exists pickem_pick_deadline_dow smallint not null default 4
    check (pickem_pick_deadline_dow between 1 and 7),
  add column if not exists pickem_pick_deadline_time time not null default time '23:59',
  add column if not exists pickem_close_dow smallint not null default 2
    check (pickem_close_dow between 1 and 7),
  add column if not exists pickem_close_time time not null default time '09:00';

create table if not exists season_weeks (
  season_id         uuid not null references seasons(id) on delete cascade,
  week              int  not null check (week > 0),
  pick_deadline_at  timestamptz,
  closes_at         timestamptz,
  closed_at         timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  primary key (season_id, week)
);

create index if not exists idx_season_weeks_closes
  on season_weeks (closes_at) where closed_at is null;

create trigger t_season_weeks_updated before update on season_weeks
  for each row execute function set_updated_at();

alter table season_weeks enable row level security;

create policy season_weeks_read on season_weeks
  for select using (is_league_member(league_of_season(season_id)));

create policy season_weeks_admin_write on season_weeks
  for all using (is_league_admin(league_of_season(season_id)))
  with check (is_league_admin(league_of_season(season_id)));

-- Spieltag geschlossen: manuell (closed_at) oder nach closes_at
create or replace function spieltag_is_closed(sid uuid, w int)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(
    (
      select sw.closed_at is not null
          or (sw.closes_at is not null and now() >= sw.closes_at)
      from season_weeks sw
      where sw.season_id = sid and sw.week = w
    ),
    false
  );
$$;

-- Tipps offen nur wenn Matchup nicht final, Spieltag offen und vor Tip-Frist
create or replace function matchup_is_open(mid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from matchups m
    left join season_weeks sw
      on sw.season_id = m.season_id and sw.week = m.week
    where m.id = mid
      and not m.is_final
      and not spieltag_is_closed(m.season_id, m.week)
      and (sw.pick_deadline_at is null or now() < sw.pick_deadline_at)
  );
$$;

-- Offene Tip-Duelle inkl. Fristen (UI)
create or replace view v_open_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick,
  sw.pick_deadline_at,
  sw.closes_at,
  sw.closed_at,
  matchup_is_open(m.id) as picks_open
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
left join season_weeks sw on sw.season_id = m.season_id and sw.week = m.week
where not m.is_final
  and not spieltag_is_closed(m.season_id, m.week)
  and (sw.pick_deadline_at is null or now() < sw.pick_deadline_at);

-- Alle Matchups eines Spieltags für Tip-Board (auch gesperrt/final)
create or replace view v_pickem_week_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.is_final, m.home_points, m.away_points,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick,
  sw.pick_deadline_at,
  sw.closes_at,
  sw.closed_at,
  matchup_is_open(m.id) as picks_open
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
left join season_weeks sw on sw.season_id = m.season_id and sw.week = m.week;

-- Spieltag-Metadaten inkl. Status
create or replace view v_pickem_weeks with (security_invoker = true) as
select
  s.id as season_id,
  s.league_id,
  w.week,
  sw.pick_deadline_at,
  sw.closes_at,
  sw.closed_at,
  spieltag_is_closed(s.id, w.week) as is_closed,
  exists (
    select 1 from matchups m
    where m.season_id = s.id and m.week = w.week and not m.is_final
  ) as has_open_matchups,
  (select count(*) from matchups m
    where m.season_id = s.id and m.week = w.week) as matchup_count
from seasons s
join lateral (
  select distinct m.week from matchups m where m.season_id = s.id
) w on true
left join season_weeks sw on sw.season_id = s.id and sw.week = w.week;

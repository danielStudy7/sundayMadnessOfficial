-- =====================================================================
-- 0010_sleeper_manager_map.sql
-- Zuordnung Sleeper-User → Manager je Liga (für Import / Re-Sync)
-- =====================================================================

create table sleeper_manager_map (
  league_id        uuid not null references leagues(id) on delete cascade,
  sleeper_user_id  text not null,
  manager_id       uuid not null references managers(id) on delete cascade,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  primary key (league_id, sleeper_user_id)
);

create index idx_sleeper_manager_map_manager
  on sleeper_manager_map (manager_id);

create trigger t_sleeper_manager_map_updated
  before update on sleeper_manager_map
  for each row execute function set_updated_at();

alter table sleeper_manager_map enable row level security;

create policy sleeper_map_read on sleeper_manager_map
  for select using (is_league_member(league_id));

create policy sleeper_map_admin_write on sleeper_manager_map
  for all using (is_league_admin(league_id))
  with check (is_league_admin(league_id));

comment on table sleeper_manager_map is
  'Maps Sleeper user_id to app managers within a league for import_sleeper.';

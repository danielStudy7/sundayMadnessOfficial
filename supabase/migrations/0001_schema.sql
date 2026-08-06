-- =====================================================================
-- 0001_schema.sql  —  Fantasy Football League App
-- Tabellen, Constraints, Indizes, updated_at-Trigger
-- Ziel-DB: Supabase / PostgreSQL 15+
-- =====================================================================

-- ---------- Enums ----------
create type league_platform as enum ('nfl_fantasy', 'sleeper', 'espn', 'yahoo', 'other');
create type member_role     as enum ('owner', 'admin', 'member');
create type invite_status   as enum ('pending', 'accepted', 'declined', 'expired');

-- ---------- updated_at Trigger-Funktion ----------
create or replace function set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------- profiles (App-User, 1:1 zu auth.users) ----------
create table profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url  text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ---------- leagues ----------
create table leagues (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  platform    league_platform not null default 'nfl_fantasy',
  external_id text,                                  -- z.B. Sleeper league_id
  created_by  uuid references auth.users(id),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- ---------- managers (Stat-Entität; optional mit Login verknüpft) ----------
create table managers (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references auth.users(id),        -- nullable: historische Manager ohne Login
  display_name text not null,
  full_name    text,
  avatar_url   text,
  is_active    boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- ---------- league_members (Mitgliedschaft + Rolle) ----------
create table league_members (
  league_id  uuid not null references leagues(id) on delete cascade,
  manager_id uuid not null references managers(id) on delete cascade,
  role       member_role not null default 'member',
  joined_at  timestamptz not null default now(),
  primary key (league_id, manager_id)
);

-- ---------- invitations (Einladung in eine Liga) ----------
create table invitations (
  id         uuid primary key default gen_random_uuid(),
  league_id  uuid not null references leagues(id) on delete cascade,
  email      text,
  token      text not null unique default encode(gen_random_bytes(16), 'hex'),
  role       member_role not null default 'member',
  status     invite_status not null default 'pending',
  invited_by uuid references auth.users(id),
  expires_at timestamptz not null default (now() + interval '14 days'),
  created_at timestamptz not null default now()
);

-- ---------- seasons ----------
create table seasons (
  id                   uuid primary key default gen_random_uuid(),
  league_id            uuid not null references leagues(id) on delete cascade,
  year                 int  not null,
  regular_season_games int  check (regular_season_games > 0),   -- "GPPS"
  num_teams            int  check (num_teams > 0),
  is_complete          boolean not null default false,
  champion_id          uuid references managers(id),
  runner_up_id         uuid references managers(id),
  toilet_bowl_id       uuid references managers(id),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  unique (league_id, year)
);

-- ---------- season_entries (Saison-Bilanz je Manager) ----------
create table season_entries (
  id                  uuid primary key default gen_random_uuid(),
  season_id           uuid not null references seasons(id) on delete cascade,
  manager_id          uuid not null references managers(id) on delete cascade,
  points_for          numeric(8,2) not null default 0 check (points_for     >= 0),
  points_against      numeric(8,2) not null default 0 check (points_against >= 0),
  wins                int not null default 0 check (wins   >= 0),
  losses              int not null default 0 check (losses >= 0),
  ties                int not null default 0 check (ties   >= 0),
  regular_season_rank int,
  final_rank          int,                                   -- 1 = Champion ... N = Letzter
  made_playoffs       boolean not null default false,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (season_id, manager_id)
);

-- ---------- matchups (wöchentliche H2H-Duelle) ----------
create table matchups (
  id              uuid primary key default gen_random_uuid(),
  season_id       uuid not null references seasons(id) on delete cascade,
  week            int  not null check (week > 0),
  is_playoff      boolean not null default false,
  is_consolation  boolean not null default false,           -- Toilet-Bowl-Bracket
  home_manager_id uuid not null references managers(id),
  away_manager_id uuid not null references managers(id),
  home_points     numeric(6,2) not null check (home_points >= 0),
  away_points     numeric(6,2) not null check (away_points >= 0),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint matchup_distinct_managers check (home_manager_id <> away_manager_id),
  unique (season_id, week, home_manager_id, away_manager_id)
);

-- ---------- nfl_players (Referenz für Trades) ----------
create table nfl_players (
  id       uuid primary key default gen_random_uuid(),
  name     text not null,
  position text,
  nfl_team text
);

-- ---------- trades ----------
create table trades (
  id          uuid primary key default gen_random_uuid(),
  season_id   uuid not null references seasons(id) on delete cascade,
  week        int,
  executed_at date,
  note        text,
  created_at  timestamptz not null default now()
);

create table trade_items (
  id              uuid primary key default gen_random_uuid(),
  trade_id        uuid not null references trades(id) on delete cascade,
  from_manager_id uuid not null references managers(id),
  to_manager_id   uuid not null references managers(id),
  player_id       uuid not null references nfl_players(id),
  points_after    numeric(6,2),
  constraint trade_distinct_managers check (from_manager_id <> to_manager_id)
);

-- ---------- achievements ----------
create table achievements (
  id          uuid primary key default gen_random_uuid(),
  code        text unique not null,
  name        text not null,
  description text,
  icon        text,
  category    text,
  is_auto     boolean not null default true
);

create table manager_achievements (
  id             uuid primary key default gen_random_uuid(),
  manager_id     uuid not null references managers(id) on delete cascade,
  achievement_id uuid not null references achievements(id) on delete cascade,
  season_id      uuid references seasons(id) on delete cascade,
  earned_at      timestamptz not null default now(),
  meta           jsonb
);

-- ---------- Indizes (FKs + häufige Queries) ----------
create index idx_league_members_manager on league_members (manager_id);
create index idx_invitations_league      on invitations (league_id);
create index idx_seasons_league          on seasons (league_id);
create index idx_season_entries_season   on season_entries (season_id);
create index idx_season_entries_manager  on season_entries (manager_id);
create index idx_matchups_season_week    on matchups (season_id, week);
create index idx_matchups_home           on matchups (home_manager_id);
create index idx_matchups_away           on matchups (away_manager_id);
create index idx_trades_season           on trades (season_id);
create index idx_trade_items_trade       on trade_items (trade_id);
create index idx_trade_items_player      on trade_items (player_id);
create index idx_managers_user           on managers (user_id);
create index idx_manager_ach_manager     on manager_achievements (manager_id);

-- ---------- updated_at Trigger ----------
create trigger t_profiles_updated       before update on profiles       for each row execute function set_updated_at();
create trigger t_leagues_updated        before update on leagues        for each row execute function set_updated_at();
create trigger t_managers_updated       before update on managers       for each row execute function set_updated_at();
create trigger t_seasons_updated        before update on seasons        for each row execute function set_updated_at();
create trigger t_season_entries_updated before update on season_entries for each row execute function set_updated_at();
create trigger t_matchups_updated       before update on matchups       for each row execute function set_updated_at();

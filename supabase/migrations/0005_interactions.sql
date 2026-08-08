-- =====================================================================
-- 0005_interactions.sql  —  Interaktions-Features
-- Trade-Tribunal, Pick'em (Wochentipps), Feed inkl. Reaktionen/Kommentaren
-- Voraussetzung: 0001–0004 sind eingespielt.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) matchups: geplante vs. abgeschlossene Spiele unterscheiden
--    is_final = false  -> Duell steht an (Basis für Pick'em & Rivalen-Banner)
-- ---------------------------------------------------------------------
alter table matchups
  add column if not exists is_final boolean not null default true;

alter table matchups alter column home_points set default 0;
alter table matchups alter column away_points set default 0;

create index if not exists idx_matchups_open on matchups (season_id, week) where not is_final;

-- ---------------------------------------------------------------------
-- 2) Trade-Tribunal — die Liga stimmt ab, die App urteilt NICHT
--    winner_manager_id = null  ->  Stimme für "fairer Deal / unentschieden"
-- ---------------------------------------------------------------------
create table trade_votes (
  id                uuid primary key default gen_random_uuid(),
  trade_id          uuid not null references trades(id)   on delete cascade,
  voter_manager_id  uuid not null references managers(id) on delete cascade,
  winner_manager_id uuid references managers(id),
  comment           text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  unique (trade_id, voter_manager_id)
);

create index idx_trade_votes_trade on trade_votes (trade_id);
create trigger t_trade_votes_updated before update on trade_votes
  for each row execute function set_updated_at();

-- ---------------------------------------------------------------------
-- 3) Pick'em — Wochentipps auf die Matchups der Liga
-- ---------------------------------------------------------------------
create table pickem_picks (
  id                  uuid primary key default gen_random_uuid(),
  matchup_id          uuid not null references matchups(id) on delete cascade,
  manager_id          uuid not null references managers(id) on delete cascade,
  predicted_winner_id uuid not null references managers(id),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  unique (matchup_id, manager_id)
);

create index idx_pickem_matchup on pickem_picks (matchup_id);
create index idx_pickem_manager on pickem_picks (manager_id);
create trigger t_pickem_updated before update on pickem_picks
  for each row execute function set_updated_at();

-- Tipp muss zu einem der beiden Teilnehmer des Matchups gehören
create or replace function pickem_winner_is_participant()
returns trigger language plpgsql as $$
declare h uuid; a uuid;
begin
  select home_manager_id, away_manager_id into h, a from matchups where id = new.matchup_id;
  if new.predicted_winner_id not in (h, a) then
    raise exception 'predicted_winner_id muss home_manager_id oder away_manager_id sein';
  end if;
  return new;
end;
$$;

create trigger t_pickem_valid_winner
  before insert or update on pickem_picks
  for each row execute function pickem_winner_is_participant();

-- Ist ein Matchup noch offen? (Sperre nach Anpfiff)
create or replace function matchup_is_open(mid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select not is_final from matchups where id = mid;
$$;

-- ---------------------------------------------------------------------
-- 4) Feed — Instagram-artiger Verlauf pro Liga
--    type: 'result' | 'trade' | 'champion' | 'sacko' | 'record' | 'fact'
--          | 'achievement' | 'post'  (post = manuell von Mitgliedern)
-- ---------------------------------------------------------------------
create table feed_items (
  id               uuid primary key default gen_random_uuid(),
  league_id        uuid not null references leagues(id)  on delete cascade,
  season_id        uuid references seasons(id)           on delete cascade,
  type             text not null check (type in
                     ('result','trade','champion','sacko','record','fact','achievement','post')),
  actor_manager_id uuid references managers(id) on delete set null,
  title            text not null,
  body             text,
  image_url        text,
  meta             jsonb,
  ref_id           uuid,                                   -- z.B. matchup_id / trade_id
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create index idx_feed_league_created on feed_items (league_id, created_at desc);
create index idx_feed_type          on feed_items (type);
create unique index uq_feed_ref     on feed_items (type, ref_id) where ref_id is not null;
create trigger t_feed_updated before update on feed_items
  for each row execute function set_updated_at();

create table feed_reactions (
  id           uuid primary key default gen_random_uuid(),
  feed_item_id uuid not null references feed_items(id) on delete cascade,
  manager_id   uuid not null references managers(id)   on delete cascade,
  emoji        text not null,
  created_at   timestamptz not null default now(),
  unique (feed_item_id, manager_id, emoji)
);
create index idx_reactions_item on feed_reactions (feed_item_id);

create table feed_comments (
  id           uuid primary key default gen_random_uuid(),
  feed_item_id uuid not null references feed_items(id) on delete cascade,
  manager_id   uuid not null references managers(id)   on delete cascade,
  body         text not null check (length(btrim(body)) > 0),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index idx_comments_item on feed_comments (feed_item_id, created_at);
create trigger t_comments_updated before update on feed_comments
  for each row execute function set_updated_at();

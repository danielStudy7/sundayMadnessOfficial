-- =====================================================================
-- 0014_sleeper_import_ids.sql
-- Idempotenter Sleeper-Re-Sync für Trades + NFL-Spieler
-- =====================================================================

alter table nfl_players
  add column if not exists sleeper_id text;

alter table trades
  add column if not exists sleeper_transaction_id text;

-- UNIQUE erlaubt mehrere NULLs (manuelle Spieler/Trades ohne Sleeper-ID).
do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'nfl_players_sleeper_id_key'
  ) then
    alter table nfl_players
      add constraint nfl_players_sleeper_id_key unique (sleeper_id);
  end if;
  if not exists (
    select 1 from pg_constraint where conname = 'trades_sleeper_transaction_id_key'
  ) then
    alter table trades
      add constraint trades_sleeper_transaction_id_key unique (sleeper_transaction_id);
  end if;
end
$$;

comment on column nfl_players.sleeper_id is
  'Sleeper player_id (z. B. "3086" oder "PHI" für Defenses).';
comment on column trades.sleeper_transaction_id is
  'Sleeper transaction_id; macht den Trade-Import idempotent.';

-- Historische Sleeper-Trades sollen den Feed/das Tribunal nicht fluten.
create or replace function feed_on_trade()
returns trigger language plpgsql security definer set search_path = public as $$
declare lid uuid;
begin
  if new.sleeper_transaction_id is not null then
    return new;
  end if;

  select s.league_id into lid from seasons s where s.id = new.season_id;
  insert into feed_items (league_id, season_id, type, title, body, ref_id, meta)
  values (
    lid, new.season_id, 'trade',
    'Neuer Trade – das Tribunal tagt',
    coalesce(new.note, 'Wer hat den besseren Deal gemacht? Jetzt abstimmen.'),
    new.id,
    jsonb_build_object('week', new.week, 'votable', true)
  )
  on conflict (type, ref_id) where ref_id is not null do nothing;
  return new;
end;
$$;

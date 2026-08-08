-- =====================================================================
-- 0006_interactions_rls.sql  —  RLS für die Interaktions-Tabellen
-- Prinzip: Liga-Mitglieder lesen alles; jeder schreibt nur im eigenen Namen.
-- =====================================================================

-- Liga-Id aus einem Trade ableiten
create or replace function league_of_trade(tid uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select league_of_season(t.season_id) from trades t where t.id = tid;
$$;

-- Liga-Id aus einem Matchup ableiten
create or replace function league_of_matchup(mid uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select league_of_season(m.season_id) from matchups m where m.id = mid;
$$;

-- Liga-Id aus einem Feed-Item ableiten
create or replace function league_of_feed_item(fid uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select league_id from feed_items where id = fid;
$$;

alter table trade_votes    enable row level security;
alter table pickem_picks   enable row level security;
alter table feed_items     enable row level security;
alter table feed_reactions enable row level security;
alter table feed_comments  enable row level security;

-- ---------- Trade-Tribunal ----------
create policy trade_votes_read on trade_votes
  for select using (is_league_member(league_of_trade(trade_id)));

create policy trade_votes_own_insert on trade_votes
  for insert with check (
    voter_manager_id = current_manager_id()
    and is_league_member(league_of_trade(trade_id))
  );

create policy trade_votes_own_update on trade_votes
  for update using (voter_manager_id = current_manager_id())
  with check (voter_manager_id = current_manager_id());

create policy trade_votes_own_delete on trade_votes
  for delete using (voter_manager_id = current_manager_id());

-- ---------- Pick'em ----------
create policy pickem_read on pickem_picks
  for select using (is_league_member(league_of_matchup(matchup_id)));

-- Tipps nur solange das Matchup offen ist (Deadline serverseitig erzwungen)
create policy pickem_own_insert on pickem_picks
  for insert with check (
    manager_id = current_manager_id()
    and is_league_member(league_of_matchup(matchup_id))
    and matchup_is_open(matchup_id)
  );

create policy pickem_own_update on pickem_picks
  for update using (manager_id = current_manager_id() and matchup_is_open(matchup_id))
  with check  (manager_id = current_manager_id() and matchup_is_open(matchup_id));

create policy pickem_own_delete on pickem_picks
  for delete using (manager_id = current_manager_id() and matchup_is_open(matchup_id));

-- ---------- Feed ----------
create policy feed_read on feed_items
  for select using (is_league_member(league_id));

-- Mitglieder dürfen eigene Beiträge posten; System-Items kommen per Trigger
create policy feed_post_insert on feed_items
  for insert with check (
    type = 'post'
    and actor_manager_id = current_manager_id()
    and is_league_member(league_id)
  );

create policy feed_own_update on feed_items
  for update using (actor_manager_id = current_manager_id() and type = 'post')
  with check  (actor_manager_id = current_manager_id() and type = 'post');

-- Eigene Posts löschen, Admins dürfen alles moderieren
create policy feed_delete on feed_items
  for delete using (
    (actor_manager_id = current_manager_id() and type = 'post')
    or is_league_admin(league_id)
  );

-- ---------- Reaktionen ----------
create policy reactions_read on feed_reactions
  for select using (is_league_member(league_of_feed_item(feed_item_id)));

create policy reactions_own_write on feed_reactions
  for insert with check (
    manager_id = current_manager_id()
    and is_league_member(league_of_feed_item(feed_item_id))
  );

create policy reactions_own_delete on feed_reactions
  for delete using (manager_id = current_manager_id());

-- ---------- Kommentare ----------
create policy comments_read on feed_comments
  for select using (is_league_member(league_of_feed_item(feed_item_id)));

create policy comments_own_insert on feed_comments
  for insert with check (
    manager_id = current_manager_id()
    and is_league_member(league_of_feed_item(feed_item_id))
  );

create policy comments_own_update on feed_comments
  for update using (manager_id = current_manager_id())
  with check (manager_id = current_manager_id());

create policy comments_delete on feed_comments
  for delete using (
    manager_id = current_manager_id()
    or is_league_admin(league_of_feed_item(feed_item_id))
  );

-- =====================================================================
-- 0002_rls.sql  —  Rollen & Zugriffsschutz (Row Level Security)
-- Startpunkt-Policies: Liga-Mitglieder lesen ihre Liga; owner/admin schreiben.
-- Bewusst einfach gehalten für eine Fun-Liga – bei Bedarf verschärfen/lockern.
-- =====================================================================

-- ---------- Helper: aktueller Manager & Rollen-Checks ----------
create or replace function current_manager_id()
returns uuid language sql stable security definer set search_path = public as $$
  select id from managers where user_id = auth.uid() limit 1;
$$;

create or replace function is_league_member(lid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from league_members lm
    where lm.league_id = lid and lm.manager_id = current_manager_id()
  );
$$;

create or replace function is_league_admin(lid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from league_members lm
    where lm.league_id = lid
      and lm.manager_id = current_manager_id()
      and lm.role in ('owner','admin')
  );
$$;

-- Liga-Id aus einer Saison ableiten (für Kind-Tabellen)
create or replace function league_of_season(sid uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select league_id from seasons where id = sid;
$$;

-- ---------- RLS aktivieren ----------
alter table profiles             enable row level security;
alter table leagues              enable row level security;
alter table managers             enable row level security;
alter table league_members       enable row level security;
alter table invitations          enable row level security;
alter table seasons              enable row level security;
alter table season_entries       enable row level security;
alter table matchups             enable row level security;
alter table nfl_players          enable row level security;
alter table trades               enable row level security;
alter table trade_items          enable row level security;
alter table achievements         enable row level security;
alter table manager_achievements enable row level security;

-- ---------- profiles: jeder verwaltet sein eigenes Profil ----------
create policy profiles_self_all on profiles
  for all using (id = auth.uid()) with check (id = auth.uid());

-- ---------- leagues ----------
create policy leagues_read on leagues
  for select using (is_league_member(id));
create policy leagues_insert on leagues
  for insert with check (auth.uid() is not null);              -- eingeloggte User dürfen Ligen anlegen
create policy leagues_admin_write on leagues
  for update using (is_league_admin(id)) with check (is_league_admin(id));
create policy leagues_admin_delete on leagues
  for delete using (is_league_admin(id));

-- ---------- managers: für alle Auth-User lesbar; admin/self schreiben ----------
create policy managers_read on managers
  for select using (auth.uid() is not null);
create policy managers_self_update on managers
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy managers_insert on managers
  for insert with check (auth.uid() is not null);

-- ---------- league_members ----------
create policy members_read on league_members
  for select using (is_league_member(league_id));
create policy members_admin_write on league_members
  for all using (is_league_admin(league_id)) with check (is_league_admin(league_id));

-- ---------- invitations ----------
create policy invitations_admin on invitations
  for all using (is_league_admin(league_id)) with check (is_league_admin(league_id));

-- ---------- seasons ----------
create policy seasons_read on seasons
  for select using (is_league_member(league_id));
create policy seasons_admin_write on seasons
  for all using (is_league_admin(league_id)) with check (is_league_admin(league_id));

-- ---------- season_entries ----------
create policy entries_read on season_entries
  for select using (is_league_member(league_of_season(season_id)));
create policy entries_admin_write on season_entries
  for all using (is_league_admin(league_of_season(season_id)))
  with check (is_league_admin(league_of_season(season_id)));

-- ---------- matchups ----------
create policy matchups_read on matchups
  for select using (is_league_member(league_of_season(season_id)));
create policy matchups_admin_write on matchups
  for all using (is_league_admin(league_of_season(season_id)))
  with check (is_league_admin(league_of_season(season_id)));

-- ---------- trades / trade_items ----------
create policy trades_read on trades
  for select using (is_league_member(league_of_season(season_id)));
create policy trades_admin_write on trades
  for all using (is_league_admin(league_of_season(season_id)))
  with check (is_league_admin(league_of_season(season_id)));

create policy trade_items_read on trade_items
  for select using (exists (
    select 1 from trades t
    where t.id = trade_id and is_league_member(league_of_season(t.season_id))));
create policy trade_items_admin_write on trade_items
  for all using (exists (
    select 1 from trades t
    where t.id = trade_id and is_league_admin(league_of_season(t.season_id))))
  with check (exists (
    select 1 from trades t
    where t.id = trade_id and is_league_admin(league_of_season(t.season_id))));

-- ---------- Referenz-/globale Tabellen ----------
create policy players_read on nfl_players
  for select using (auth.uid() is not null);
create policy players_write on nfl_players
  for all using (auth.uid() is not null) with check (auth.uid() is not null);

create policy achievements_read on achievements
  for select using (auth.uid() is not null);

create policy manager_ach_read on manager_achievements
  for select using (auth.uid() is not null);
create policy manager_ach_write on manager_achievements
  for all using (auth.uid() is not null) with check (auth.uid() is not null);

-- HINWEIS: Datenpflege (Import historischer Saisons) am besten über den
-- service_role-Key im Backend/Skript – dieser umgeht RLS.

-- =====================================================================
-- 0015_rls_hardening.sql
-- Schließt zwei RLS-Lücken aus 0002 und macht die Konto-Löschung möglich.
--
-- 1) nfl_players und manager_achievements waren mit
--    `for all using (auth.uid() is not null)` für jeden eingeloggten Account
--    beschreibbar. Ein einzelner Nutzer konnte damit ligaübergreifend Badges
--    vergeben und die globale Spielertabelle leeren.
-- 2) leagues.created_by, managers.user_id und invitations.invited_by
--    referenzierten auth.users ohne ON DELETE. auth.admin.deleteUser lief
--    dadurch in eine Fremdschlüsselverletzung — die Löschung nach Art. 17
--    DSGVO war technisch nicht durchführbar.
-- =====================================================================

-- ---------- Helper ----------

-- Ist der aufrufende Nutzer in mindestens einer Liga owner/admin?
create or replace function is_any_league_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from league_members lm
    where lm.manager_id = current_manager_id()
      and lm.role in ('owner','admin')
  );
$$;

-- Darf der aufrufende Nutzer diesem Manager dieses Badge verleihen?
-- Bedingung 1: Ziel-Manager und Aufrufer teilen eine Liga, in der der
--              Aufrufer owner/admin ist.
-- Bedingung 2: Ist das Badge an eine Saison gebunden, muss der Aufrufer
--              zusätzlich Admin genau dieser Liga sein — sonst könnte ein
--              Admin aus Liga A ein Badge in der Saison von Liga B setzen.
create or replace function can_award_achievement(
  target_manager uuid,
  target_season  uuid
)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from league_members admin_membership
    join league_members target_membership
      on target_membership.league_id = admin_membership.league_id
    where admin_membership.manager_id = current_manager_id()
      and admin_membership.role in ('owner','admin')
      and target_membership.manager_id = target_manager
  )
  and (
    target_season is null
    or is_league_admin(league_of_season(target_season))
  );
$$;

-- ---------- nfl_players ----------
-- Die globale Spielertabelle ist Referenzdatenbestand. Anlegen muss aus dem
-- Client möglich bleiben, weil _findOrCreatePlayer beim Erfassen eines Trades
-- unbekannte Spieler nachträgt — das passiert aber nur im Trade-Flow, der
-- ohnehin Liga-Admins vorbehalten ist. Ändern und Löschen bleibt komplett
-- dem service_role-Key vorbehalten (Sleeper-Import), der RLS umgeht.
drop policy if exists players_write on nfl_players;

create policy players_admin_insert on nfl_players
  for insert with check (is_any_league_admin());

-- ---------- manager_achievements ----------
drop policy if exists manager_ach_write on manager_achievements;

create policy manager_ach_admin_insert on manager_achievements
  for insert with check (can_award_achievement(manager_id, season_id));

create policy manager_ach_admin_update on manager_achievements
  for update using (can_award_achievement(manager_id, season_id))
  with check (can_award_achievement(manager_id, season_id));

create policy manager_ach_admin_delete on manager_achievements
  for delete using (can_award_achievement(manager_id, season_id));

-- ---------- Konto-Löschung: Fremdschlüssel entschärfen ----------
-- Alle drei Spalten sind nullable. SET NULL statt CASCADE, damit Ligen,
-- Statistiken und die Historie erhalten bleiben, wenn ein Nutzer sein Konto
-- löscht — es verschwindet nur die Verknüpfung zur Identität.

alter table leagues
  drop constraint if exists leagues_created_by_fkey;
alter table leagues
  add constraint leagues_created_by_fkey
  foreign key (created_by) references auth.users(id) on delete set null;

alter table managers
  drop constraint if exists managers_user_id_fkey;
alter table managers
  add constraint managers_user_id_fkey
  foreign key (user_id) references auth.users(id) on delete set null;

alter table invitations
  drop constraint if exists invitations_invited_by_fkey;
alter table invitations
  add constraint invitations_invited_by_fkey
  foreign key (invited_by) references auth.users(id) on delete set null;

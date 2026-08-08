-- =====================================================================
-- 0006_league_membership.sql  —  Ligen anlegen, einladen, beitreten
--
-- Die Policies aus 0002_rls.sql lassen zwei Abläufe bewusst offen, die der
-- Client per direktem Insert/Update nicht lösen kann:
--
--   1) Liga erstellen: `leagues_insert` erlaubt das Anlegen der Liga, aber
--      `members_admin_write` verlangt für den league_members-Insert bereits
--      `is_league_admin(league_id)`. Der Ersteller könnte sich also nie selbst
--      als owner eintragen (Henne-Ei). Zusätzlich greift `leagues_read` erst
--      nach der Mitgliedschaft, ein `insert(...).select()` käme leer zurück.
--
--   2) Einladung einlösen: `invitations_admin` ist die einzige Policy auf
--      invitations. Eingeladene dürfen ihren eigenen Token weder lesen noch
--      auf 'accepted' setzen und sich nicht in league_members eintragen.
--
-- Beide Abläufe laufen deshalb über SECURITY-DEFINER-Funktionen, die den
-- Zugriff selbst prüfen. Alles andere (Ligen lesen, Mitglieder lesen, Rollen
-- ändern, Einladungen anlegen) funktioniert direkt über die Policies.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Manager des eingeloggten Users holen bzw. anlegen.
-- managers.user_id ist nullable (historische Manager ohne Login), deshalb
-- gibt es keinen Unique-Index — wir suchen zuerst und legen nur bei Bedarf an.
-- ---------------------------------------------------------------------
create or replace function ensure_current_manager(p_display_name text default null)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid        uuid := auth.uid();
  v_manager_id uuid;
  v_name       text;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  select id into v_manager_id from managers where user_id = v_uid limit 1;
  if v_manager_id is not null then
    return v_manager_id;
  end if;

  -- Anzeigename in derselben Reihenfolge wie SupabaseUserMapper: expliziter
  -- Wert, dann Profil, dann Auth-Metadaten, zuletzt der E-Mail-Localpart.
  v_name := nullif(btrim(coalesce(p_display_name, '')), '');

  if v_name is null then
    select nullif(btrim(coalesce(p.display_name, '')), '')
      into v_name
      from profiles p
     where p.id = v_uid;
  end if;

  if v_name is null then
    select coalesce(
             nullif(btrim(coalesce(u.raw_user_meta_data ->> 'username', '')), ''),
             nullif(btrim(coalesce(u.raw_user_meta_data ->> 'full_name', '')), ''),
             nullif(btrim(coalesce(u.raw_user_meta_data ->> 'name', '')), ''),
             nullif(split_part(coalesce(u.email, ''), '@', 1), '')
           )
      into v_name
      from auth.users u
     where u.id = v_uid;
  end if;

  insert into managers (user_id, display_name)
  values (v_uid, coalesce(v_name, 'Manager'))
  returning id into v_manager_id;

  return v_manager_id;
end;
$$;

comment on function ensure_current_manager(text) is
  'Liefert managers.id zu auth.uid() und legt den Manager bei Bedarf an.';

-- ---------------------------------------------------------------------
-- Liga anlegen: Liga + eigener Manager + owner-Mitgliedschaft in einem Rutsch.
-- ---------------------------------------------------------------------
create or replace function create_league(
  p_name                 text,
  p_platform             league_platform default 'nfl_fantasy',
  p_external_id          text default null,
  p_manager_display_name text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid        uuid := auth.uid();
  v_name       text := nullif(btrim(coalesce(p_name, '')), '');
  v_manager_id uuid;
  v_league_id  uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  if v_name is null then
    raise exception 'league_name_required';
  end if;

  v_manager_id := ensure_current_manager(p_manager_display_name);

  insert into leagues (name, platform, external_id, created_by)
  values (
    v_name,
    coalesce(p_platform, 'nfl_fantasy'),
    nullif(btrim(coalesce(p_external_id, '')), ''),
    v_uid
  )
  returning id into v_league_id;

  insert into league_members (league_id, manager_id, role)
  values (v_league_id, v_manager_id, 'owner');

  return v_league_id;
end;
$$;

comment on function create_league(text, league_platform, text, text) is
  'Legt eine Liga an und trägt den aufrufenden User als owner ein.';

-- ---------------------------------------------------------------------
-- Einladung prüfen (vor dem Beitritt): Liga-Name, Rolle und Status.
-- Liest bewusst nur die Felder, die Eingeladene sehen dürfen — keine
-- E-Mail-Adresse und keine Liste anderer Einladungen.
-- ---------------------------------------------------------------------
create or replace function invitation_preview(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid    uuid := auth.uid();
  v_inv    invitations;
  v_league leagues;
  v_status invite_status;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  select * into v_inv from invitations where token = btrim(coalesce(p_token, ''));
  if not found then
    raise exception 'invitation_not_found';
  end if;

  select * into v_league from leagues where id = v_inv.league_id;

  v_status := case
    when v_inv.status = 'pending' and v_inv.expires_at <= now() then 'expired'::invite_status
    else v_inv.status
  end;

  return jsonb_build_object(
    'league_id',   v_inv.league_id,
    'league_name', v_league.name,
    'role',        v_inv.role,
    'status',      v_status,
    'expires_at',  v_inv.expires_at,
    'is_member',   exists (
      select 1
        from league_members lm
        join managers m on m.id = lm.manager_id
       where lm.league_id = v_inv.league_id
         and m.user_id = v_uid
    )
  );
end;
$$;

comment on function invitation_preview(text) is
  'Status einer Einladung für Eingeladene (umgeht invitations_admin bewusst).';

-- ---------------------------------------------------------------------
-- Einladung einlösen: Mitgliedschaft anlegen und Einladung auf accepted setzen.
-- Idempotent — wer bereits Mitglied ist, bekommt die league_id zurück.
-- ---------------------------------------------------------------------
create or replace function redeem_invitation(
  p_token                text,
  p_manager_display_name text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid        uuid := auth.uid();
  v_inv        invitations;
  v_manager_id uuid;
begin
  if v_uid is null then
    raise exception 'not_authenticated';
  end if;

  select * into v_inv
    from invitations
   where token = btrim(coalesce(p_token, ''))
     for update;

  if not found then
    raise exception 'invitation_not_found';
  end if;

  if v_inv.status = 'declined' then
    raise exception 'invitation_declined';
  end if;

  if v_inv.status = 'expired' or v_inv.expires_at <= now() then
    raise exception 'invitation_expired';
  end if;

  v_manager_id := ensure_current_manager(p_manager_display_name);

  if v_inv.status = 'accepted'
     and not exists (
       select 1 from league_members lm
        where lm.league_id = v_inv.league_id
          and lm.manager_id = v_manager_id
     )
  then
    -- Token wurde bereits von jemand anderem eingelöst.
    raise exception 'invitation_already_used';
  end if;

  insert into league_members (league_id, manager_id, role)
  values (v_inv.league_id, v_manager_id, v_inv.role)
  on conflict (league_id, manager_id) do nothing;

  update invitations set status = 'accepted' where id = v_inv.id;

  return v_inv.league_id;
end;
$$;

comment on function redeem_invitation(text, text) is
  'Löst eine Einladung ein: league_members-Eintrag + invitations.status = accepted.';

-- ---------------------------------------------------------------------
-- Schutz: Die letzte owner-Zeile einer Liga darf nicht wegfallen.
-- `members_admin_write` erlaubt Admins sonst, sich selbst (und damit die Liga)
-- führungslos zu machen.
-- ---------------------------------------------------------------------
create or replace function enforce_last_league_owner()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_loses_owner boolean;
begin
  -- Bei DELETE ist NEW nicht belegt, deshalb getrennte Zweige statt einer
  -- Bedingung, die auf die Auswertungsreihenfolge von OR baut.
  if tg_op = 'DELETE' then
    v_loses_owner := old.role = 'owner';
  else
    v_loses_owner := old.role = 'owner' and new.role <> 'owner';
  end if;

  -- Wird die ganze Liga gelöscht, räumt die FK-Kaskade auch die owner-Zeile
  -- ab. Das ist kein Führungswechsel und darf nicht blockiert werden.
  if v_loses_owner
     and exists (select 1 from leagues where id = old.league_id)
     and (
       select count(*) from league_members
        where league_id = old.league_id and role = 'owner'
     ) <= 1
  then
    raise exception 'last_owner';
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

drop trigger if exists t_league_members_last_owner on league_members;
create trigger t_league_members_last_owner
  before update or delete on league_members
  for each row
  execute function enforce_last_league_owner();

-- ---------------------------------------------------------------------
-- Ausführungsrechte: nur eingeloggte User, nicht anon.
-- ---------------------------------------------------------------------
revoke all on function ensure_current_manager(text) from public;
revoke all on function create_league(text, league_platform, text, text) from public;
revoke all on function invitation_preview(text) from public;
revoke all on function redeem_invitation(text, text) from public;

grant execute on function ensure_current_manager(text) to authenticated, service_role;
grant execute on function create_league(text, league_platform, text, text) to authenticated, service_role;
grant execute on function invitation_preview(text) to authenticated, service_role;
grant execute on function redeem_invitation(text, text) to authenticated, service_role;

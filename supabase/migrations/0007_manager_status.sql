-- =====================================================================
-- 0007_manager_status.sql
-- Manager-Status (active | ausgetreten) + Unique display_name für Upserts
-- =====================================================================

create type manager_status as enum ('active', 'ausgetreten');

alter table managers
  add column status manager_status not null default 'active';

-- Bestehende Zeilen: is_active bleibt Quelle der Wahrheit beim Backfill.
update managers
set status = case
  when is_active then 'active'::manager_status
  else 'ausgetreten'::manager_status
end;

comment on column managers.status is
  'active = spielt (noch) mit; ausgetreten = historisch, bleibt in Stats.';

-- is_active und status spiegeln sich gegenseitig (Legacy-Spalte bleibt nutzbar).
create or replace function managers_sync_status_active()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    if new.status is distinct from 'active'::manager_status
       and new.status is distinct from 'ausgetreten'::manager_status then
      new.status := case
        when new.is_active then 'active'::manager_status
        else 'ausgetreten'::manager_status
      end;
    end if;
    new.is_active := (new.status = 'active');
    return new;
  end if;

  if new.status is distinct from old.status then
    new.is_active := (new.status = 'active');
  elsif new.is_active is distinct from old.is_active then
    new.status := case
      when new.is_active then 'active'::manager_status
      else 'ausgetreten'::manager_status
    end;
  else
    new.is_active := (new.status = 'active');
  end if;

  return new;
end;
$$;

drop trigger if exists t_managers_sync_status_active on managers;
create trigger t_managers_sync_status_active
  before insert or update on managers
  for each row execute function managers_sync_status_active();

-- Für PostgREST-Upserts: on_conflict=display_name
do $$
begin
  alter table managers
    add constraint managers_display_name_key unique (display_name);
exception
  when duplicate_object then null;
  when unique_violation then
    raise exception
      'managers.display_name hat Duplikate – vor Unique-Constraint bereinigen';
end;
$$;

-- Profil-Tabelle: ein Datensatz pro Auth-Nutzer, automatisch bei Signup angelegt.

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is
  'App-Profil pro Nutzer. Wird per Trigger bei Signup aus raw_user_meta_data befüllt.';

alter table public.profiles enable row level security;

create policy "Nutzer liest eigenes Profil"
  on public.profiles
  for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "Nutzer aktualisiert eigenes Profil"
  on public.profiles
  for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- updated_at automatisch pflegen.
create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row
  execute function public.set_updated_at();

-- Bei Signup automatisch ein Profil anlegen (username aus signUp(data: {...})).
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    nullif(trim(coalesce(new.raw_user_meta_data ->> 'username', '')), '')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

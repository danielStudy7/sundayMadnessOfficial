-- =====================================================================
-- 0005_profile_signup_trigger.sql  —  Profil-Anlage beim Signup
--
-- 0001_schema.sql legt `profiles` mit display_name/avatar_url an, füllt die
-- Tabelle aber nicht. Diese Migration ergänzt den Trigger, der bei jedem
-- neuen auth.users-Eintrag automatisch ein Profil erzeugt.
--
-- Ersetzt die frühere Migration 20260804000000_create_profiles.sql, die eine
-- abweichende profiles-Variante mit `username` definierte und nicht zum
-- ausgerollten Schema passte.
-- =====================================================================

-- Reste der alten Variante entfernen, damit die Migration auch auf einer
-- bereits migrierten Datenbank sauber durchläuft.
drop trigger if exists on_auth_user_created on auth.users;
drop function if exists public.handle_new_user();

-- Signup-Metadaten: Email/Password liefert `username` (siehe
-- SupabaseAuthRepository.registerWithEmailAndPassword), Google/Apple liefern
-- `full_name` bzw. `name`. Reihenfolge identisch zu SupabaseUserMapper.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
begin
  insert into public.profiles (id, display_name, avatar_url)
  values (
    new.id,
    nullif(trim(coalesce(
      meta ->> 'username',
      meta ->> 'full_name',
      meta ->> 'name',
      ''
    )), ''),
    nullif(trim(coalesce(
      meta ->> 'avatar_url',
      meta ->> 'picture',
      ''
    )), '')
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

comment on function public.handle_new_user() is
  'Legt beim Signup automatisch public.profiles an (display_name aus den Auth-Metadaten).';

-- =====================================================================
-- 0008_feed_automation.sql  —  Der Feed befüllt sich selbst
-- Trigger schreiben System-Items; Mitglieder posten zusätzlich manuell (type='post').
-- security definer, damit die Trigger nicht an den Feed-RLS-Policies scheitern.
-- =====================================================================

-- ---------- Ergebnis eines Matchups ----------
create or replace function feed_on_matchup_final()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  lid uuid; yr int;
  win_name text; lose_name text; win_pts numeric; lose_pts numeric;
begin
  if new.is_final and not coalesce(old.is_final, false) then
    select s.league_id, s.year into lid, yr from seasons s where s.id = new.season_id;

    if new.home_points >= new.away_points then
      select display_name into win_name  from managers where id = new.home_manager_id;
      select display_name into lose_name from managers where id = new.away_manager_id;
      win_pts := new.home_points; lose_pts := new.away_points;
    else
      select display_name into win_name  from managers where id = new.away_manager_id;
      select display_name into lose_name from managers where id = new.home_manager_id;
      win_pts := new.away_points; lose_pts := new.home_points;
    end if;

    insert into feed_items (league_id, season_id, type, title, body, ref_id, meta)
    values (
      lid, new.season_id, 'result',
      'Woche ' || new.week || ': ' || win_name || ' schlägt ' || lose_name,
      win_pts || ' : ' || lose_pts,
      new.id,
      jsonb_build_object('week', new.week, 'year', yr,
                         'margin', round(win_pts - lose_pts, 2),
                         'is_playoff', new.is_playoff)
    )
    on conflict (type, ref_id) where ref_id is not null do nothing;
  end if;
  return new;
end;
$$;

create trigger t_feed_matchup_final
  after update on matchups
  for each row execute function feed_on_matchup_final();

-- ---------- Neuer Trade → Tribunal eröffnen ----------
create or replace function feed_on_trade()
returns trigger language plpgsql security definer set search_path = public as $$
declare lid uuid;
begin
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

create trigger t_feed_trade
  after insert on trades
  for each row execute function feed_on_trade();

-- ---------- Saisonende: Champion & Sacko ----------
create or replace function feed_on_season_result()
returns trigger language plpgsql security definer set search_path = public as $$
declare nm text;
begin
  if new.champion_id is not null and new.champion_id is distinct from old.champion_id then
    select display_name into nm from managers where id = new.champion_id;
    insert into feed_items (league_id, season_id, type, actor_manager_id, title, body, ref_id, meta)
    values (new.league_id, new.id, 'champion', new.champion_id,
            nm || ' ist Champion ' || new.year || '!',
            'Der Titel geht dieses Jahr an ' || nm || '.',
            new.id, jsonb_build_object('year', new.year))
    on conflict (type, ref_id) where ref_id is not null do nothing;
  end if;

  if new.toilet_bowl_id is not null and new.toilet_bowl_id is distinct from old.toilet_bowl_id then
    select display_name into nm from managers where id = new.toilet_bowl_id;
    insert into feed_items (league_id, season_id, type, actor_manager_id, title, body, ref_id, meta)
    values (new.league_id, new.id, 'sacko', new.toilet_bowl_id,
            nm || ' ist Sacko ' || new.year || '.',
            'Ein Jahr Schande. Die Uhr läuft.',
            new.id, jsonb_build_object('year', new.year))
    on conflict (type, ref_id) where ref_id is not null do nothing;
  end if;

  return new;
end;
$$;

create trigger t_feed_season_result
  after update on seasons
  for each row execute function feed_on_season_result();

-- ---------- Verliehenes Achievement ----------
create or replace function feed_on_achievement()
returns trigger language plpgsql security definer set search_path = public as $$
declare lid uuid; nm text; ach text;
begin
  select display_name into nm  from managers     where id = new.manager_id;
  select name         into ach from achievements where id = new.achievement_id;
  select s.league_id  into lid from seasons s     where s.id = new.season_id;

  if lid is null then
    select lm.league_id into lid from league_members lm
    where lm.manager_id = new.manager_id limit 1;
  end if;

  if lid is not null then
    insert into feed_items (league_id, season_id, type, actor_manager_id, title, body, ref_id, meta)
    values (lid, new.season_id, 'achievement', new.manager_id,
            nm || ' hat ein Abzeichen erhalten: ' || ach, null, new.id, new.meta)
    on conflict (type, ref_id) where ref_id is not null do nothing;
  end if;
  return new;
end;
$$;

create trigger t_feed_achievement
  after insert on manager_achievements
  for each row execute function feed_on_achievement();

-- ---------- Fakt des Tages in den Feed schieben ----------
-- Manuell oder per pg_cron aufrufbar: select post_daily_fact('<league_id>');
create or replace function post_daily_fact(lid uuid)
returns void language plpgsql security definer set search_path = public as $$
declare f record;
begin
  select * into f from random_league_fact(lid);
  if f.fact is null then return; end if;

  if exists (
    select 1 from feed_items
    where league_id = lid and type = 'fact' and created_at > now() - interval '20 hours'
  ) then
    return;
  end if;

  insert into feed_items (league_id, type, actor_manager_id, title, body, meta)
  values (lid, 'fact', f.manager_id, 'Fakt des Tages', f.fact,
          jsonb_build_object('category', f.category, 'year', f.year));
end;
$$;

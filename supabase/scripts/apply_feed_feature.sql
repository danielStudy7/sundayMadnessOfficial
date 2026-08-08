-- =====================================================================
-- apply_feed_feature.sql
-- Einmalig im Supabase Dashboard → SQL Editor ausführen.
-- Enthält: Feed-Tabellen, RLS, Views (v_feed), Automation-Trigger, Realtime.
-- Voraussetzung: Schema 0001–0004 (+ League-Membership) sind eingespielt.
-- =====================================================================

-- >>> 0005_interactions.sql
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

-- >>> 0006_interactions_rls.sql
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

-- >>> 0007_interactions_views.sql
-- =====================================================================
-- 0007_interactions_views.sql  —  Views für die Interaktions-Features
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0) Basis-Views um is_final erweitern
--    Geplante Matchups (is_final = false) dürfen Statistiken nicht verfälschen.
-- ---------------------------------------------------------------------
create or replace view v_matchup_sides with (security_invoker = true) as
select season_id, week, is_playoff, home_manager_id as manager_id,
       away_manager_id as opponent_id, home_points as pf, away_points as pa,
       id as matchup_id, is_final
from matchups
union all
select season_id, week, is_playoff, away_manager_id, home_manager_id,
       away_points, home_points, id, is_final
from matchups;

create or replace view v_weekly_scores with (security_invoker = true) as
select season_id, week, manager_id, pf as score
from v_matchup_sides where is_final;

create or replace view v_head_to_head with (security_invoker = true) as
select
  manager_id, opponent_id,
  count(*)                        as games,
  count(*) filter (where pf > pa) as wins,
  count(*) filter (where pf < pa) as losses,
  count(*) filter (where pf = pa) as ties,
  round(avg(pf),2)                as avg_pf,
  round(avg(pa),2)                as avg_pa,
  max(pf - pa)                    as biggest_win_margin
from v_matchup_sides
where is_final
group by manager_id, opponent_id;

-- ---------------------------------------------------------------------
-- 1) Trade-Tribunal
--    WICHTIG: v_trade_sides_blind enthält bewusst KEINE Punkte —
--    die Abstimmung soll unbeeinflusst sein. Die Auflösung mit
--    points_after kommt weiterhin aus v_trade_evaluation.
-- ---------------------------------------------------------------------
create view v_trade_sides_blind with (security_invoker = true) as
select
  ti.trade_id,
  t.season_id,
  ti.to_manager_id as manager_id,
  m.display_name,
  count(*)         as players_received,
  jsonb_agg(jsonb_build_object(
    'name', p.name, 'position', p.position, 'nfl_team', p.nfl_team
  ) order by p.name) as players
from trade_items ti
join trades      t on t.id = ti.trade_id
join managers    m on m.id = ti.to_manager_id
join nfl_players p on p.id = ti.player_id
group by ti.trade_id, t.season_id, ti.to_manager_id, m.display_name;

-- Stimmenverteilung je Trade (null = "fairer Deal")
create view v_trade_vote_breakdown with (security_invoker = true) as
select
  tv.trade_id,
  tv.winner_manager_id,
  coalesce(m.display_name, 'Fairer Deal') as label,
  count(*)                                as votes,
  round(100.0 * count(*)
        / sum(count(*)) over (partition by tv.trade_id), 1) as pct
from trade_votes tv
left join managers m on m.id = tv.winner_manager_id
group by tv.trade_id, tv.winner_manager_id, m.display_name;

create view v_trade_vote_summary with (security_invoker = true) as
select
  t.id as trade_id,
  t.season_id,
  count(tv.*)                                                as total_votes,
  count(tv.*) filter (where tv.winner_manager_id is null)     as votes_fair,
  bool_or(tv.voter_manager_id = current_manager_id())         as has_voted
from trades t
left join trade_votes tv on tv.trade_id = t.id
group by t.id, t.season_id;

-- ---------------------------------------------------------------------
-- 2) Was-wäre-wenn: Bilanz mit dem Spielplan eines anderen Managers
--    Wochen, in denen der Plangeber gegen den Manager selbst spielte,
--    werden übersprungen.
-- ---------------------------------------------------------------------
create view v_what_if_schedule with (security_invoker = true) as
select
  a.season_id,
  a.manager_id,
  b.manager_id                                as schedule_of,
  count(*)                                    as games,
  count(*) filter (where a.pf > opp.score)    as wins,
  count(*) filter (where a.pf < opp.score)    as losses,
  count(*) filter (where a.pf = opp.score)    as ties,
  round(count(*) filter (where a.pf > opp.score)::numeric
        / nullif(count(*) filter (where a.pf <> opp.score),0), 3) as win_pct
from v_matchup_sides a
join v_matchup_sides b
  on  b.season_id = a.season_id
  and b.week      = a.week
  and b.manager_id <> a.manager_id
join v_weekly_scores opp
  on  opp.season_id  = a.season_id
  and opp.week       = a.week
  and opp.manager_id = b.opponent_id
where a.is_final and b.is_final
  and b.opponent_id <> a.manager_id
group by a.season_id, a.manager_id, b.manager_id;

-- Zusammenfassung: echte Bilanz vs. bester/schlechtester Alternativ-Spielplan
create view v_what_if_summary with (security_invoker = true) as
with actual as (
  select season_id, manager_id,
         count(*) filter (where pf > pa) as wins,
         count(*) filter (where pf < pa) as losses,
         count(*) filter (where pf = pa) as ties
  from v_matchup_sides where is_final
  group by season_id, manager_id
)
select
  a.season_id, a.manager_id,
  a.wins as actual_wins, a.losses as actual_losses, a.ties as actual_ties,
  max(w.wins)                     as best_case_wins,
  min(w.wins)                     as worst_case_wins,
  round(avg(w.wins),2)            as avg_wins_all_schedules,
  round(avg(w.wins) - a.wins, 2)  as wins_vs_average
from actual a
join v_what_if_schedule w
  on w.season_id = a.season_id and w.manager_id = a.manager_id
group by a.season_id, a.manager_id, a.wins, a.losses, a.ties;

-- ---------------------------------------------------------------------
-- 3) Pick'em — Wochentipps
-- ---------------------------------------------------------------------
create view v_pickem_results with (security_invoker = true) as
select
  p.id as pick_id, p.matchup_id, m.season_id, m.week,
  p.manager_id, p.predicted_winner_id,
  case
    when m.home_points > m.away_points then m.home_manager_id
    when m.away_points > m.home_points then m.away_manager_id
  end as actual_winner_id,
  case
    when m.home_points = m.away_points then null            -- Unentschieden: neutral
    when p.predicted_winner_id = case
           when m.home_points > m.away_points then m.home_manager_id
           else m.away_manager_id end then true
    else false
  end as is_correct
from pickem_picks p
join matchups m on m.id = p.matchup_id
where m.is_final;

create view v_pickem_standings with (security_invoker = true) as
select
  r.season_id,
  r.manager_id,
  mg.display_name,
  count(*) filter (where r.is_correct is not null)  as picks_graded,
  count(*) filter (where r.is_correct)              as correct,
  round(100.0 * count(*) filter (where r.is_correct)
        / nullif(count(*) filter (where r.is_correct is not null),0), 1) as accuracy_pct
from v_pickem_results r
join managers mg on mg.id = r.manager_id
group by r.season_id, r.manager_id, mg.display_name;

-- Offene Matchups inkl. Info, ob der aktuelle User schon getippt hat
create view v_open_matchups with (security_invoker = true) as
select
  m.id as matchup_id, m.season_id, s.league_id, s.year, m.week,
  m.home_manager_id, hm.display_name as home_name,
  m.away_manager_id, am.display_name as away_name,
  exists (select 1 from pickem_picks p
          where p.matchup_id = m.id and p.manager_id = current_manager_id()) as has_picked,
  (select p.predicted_winner_id from pickem_picks p
    where p.matchup_id = m.id and p.manager_id = current_manager_id())       as my_pick
from matchups m
join seasons  s  on s.id = m.season_id
join managers hm on hm.id = m.home_manager_id
join managers am on am.id = m.away_manager_id
where not m.is_final;

-- ---------------------------------------------------------------------
-- 4) Rivalen-Banner — anstehendes Duell + Historie
-- ---------------------------------------------------------------------
create view v_rivalry_banner with (security_invoker = true) as
select
  o.matchup_id, o.season_id, o.league_id, o.week,
  side.manager_id, side.opponent_id,
  mg.display_name  as manager_name,
  og.display_name  as opponent_name,
  coalesce(h.games,0)  as h2h_games,
  coalesce(h.wins,0)   as h2h_wins,
  coalesce(h.losses,0) as h2h_losses,
  coalesce(h.ties,0)   as h2h_ties,
  h.avg_pf, h.avg_pa,
  last.week    as last_meeting_week,
  last.year    as last_meeting_year,
  last.pf      as last_pf,
  last.pa      as last_pa
from v_open_matchups o
cross join lateral (
  values (o.home_manager_id, o.away_manager_id),
         (o.away_manager_id, o.home_manager_id)
) as side(manager_id, opponent_id)
join managers mg on mg.id = side.manager_id
join managers og on og.id = side.opponent_id
left join v_head_to_head h
  on h.manager_id = side.manager_id and h.opponent_id = side.opponent_id
left join lateral (
  select ms.week, ms.pf, ms.pa, sn.year
  from v_matchup_sides ms
  join seasons sn on sn.id = ms.season_id
  where ms.is_final
    and ms.manager_id  = side.manager_id
    and ms.opponent_id = side.opponent_id
  order by sn.year desc, ms.week desc
  limit 1
) last on true;

-- ---------------------------------------------------------------------
-- 5) Zufällige Fakten
-- ---------------------------------------------------------------------
create view v_league_facts with (security_invoker = true) as
-- Höchster Wochen-Score
select s.league_id, 'weekly_high' as category, m.id as manager_id, s.year,
       m.display_name || ' hält den Wochenrekord: ' || ws.score
         || ' Punkte in Woche ' || ws.week || ' (' || s.year || ').' as fact
from v_weekly_scores ws
join seasons  s on s.id = ws.season_id
join managers m on m.id = ws.manager_id
where ws.score = (select max(w2.score) from v_weekly_scores w2
                  join seasons s2 on s2.id = w2.season_id
                  where s2.league_id = s.league_id)

union all
-- Höchster Sieg-Abstand
select s.league_id, 'blowout', m.id, s.year,
       m.display_name || ' gewann in Woche ' || ms.week || ' ' || s.year
         || ' mit ' || round(ms.pf - ms.pa,2) || ' Punkten Vorsprung – Ligarekord.'
from v_matchup_sides ms
join seasons  s on s.id = ms.season_id
join managers m on m.id = ms.manager_id
where ms.is_final
  and ms.pf - ms.pa = (select max(m2.pf - m2.pa) from v_matchup_sides m2
                       join seasons s2 on s2.id = m2.season_id
                       where s2.league_id = s.league_id and m2.is_final)

union all
-- Knappstes Spiel
select s.league_id, 'nailbiter', m.id, s.year,
       'Nur ' || round(ms.pf - ms.pa,2) || ' Punkte trennten ' || m.display_name
         || ' vom Gegner in Woche ' || ms.week || ' ' || s.year || '.'
from v_matchup_sides ms
join seasons  s on s.id = ms.season_id
join managers m on m.id = ms.manager_id
where ms.is_final and ms.pf > ms.pa
  and ms.pf - ms.pa = (select min(m2.pf - m2.pa) from v_matchup_sides m2
                       join seasons s2 on s2.id = m2.season_id
                       where s2.league_id = s.league_id and m2.is_final and m2.pf > m2.pa)

union all
-- Beste Saison nach Punkten
select s.league_id, 'season_high', m.id, s.year,
       m.display_name || ' sammelte ' || se.points_for || ' Punkte in ' || s.year
         || ' – die stärkste Saison der Ligageschichte.'
from season_entries se
join seasons  s on s.id = se.season_id
join managers m on m.id = se.manager_id
where se.points_for = (select max(se2.points_for) from season_entries se2
                       join seasons s2 on s2.id = se2.season_id
                       where s2.league_id = s.league_id)

union all
-- Titelsammler
select s.league_id, 'titles', m.id, null,
       m.display_name || ' führt die Titelwertung mit '
         || count(*) || ' Championship(s) an.'
from seasons s
join managers m on m.id = s.champion_id
group by s.league_id, m.id, m.display_name
having count(*) = (select max(c) from (
        select count(*) c from seasons s3
        where s3.league_id = s.league_id and s3.champion_id is not null
        group by s3.champion_id) x)

union all
-- Sacko-Abo
select s.league_id, 'sacko', m.id, null,
       m.display_name || ' war schon ' || count(*) || '-mal Sacko. Respekt.'
from seasons s
join managers m on m.id = s.toilet_bowl_id
group by s.league_id, m.id, m.display_name
having count(*) >= 2;

-- Ein zufälliger Fakt für die gewählte Liga
create or replace function random_league_fact(lid uuid)
returns table (category text, fact text, manager_id uuid, year int)
language sql stable security invoker set search_path = public as $$
  select f.category, f.fact, f.manager_id, f.year
  from v_league_facts f
  where f.league_id = lid
  order by random()
  limit 1;
$$;

-- ---------------------------------------------------------------------
-- 6) Feed inkl. Reaktions- und Kommentarzähler
-- ---------------------------------------------------------------------
create view v_feed with (security_invoker = true) as
select
  fi.id, fi.league_id, fi.season_id, fi.type, fi.title, fi.body,
  fi.image_url, fi.meta, fi.ref_id, fi.created_at,
  fi.actor_manager_id,
  m.display_name as actor_name,
  m.avatar_url   as actor_avatar,
  (select count(*) from feed_reactions r where r.feed_item_id = fi.id) as reaction_count,
  (select count(*) from feed_comments  c where c.feed_item_id = fi.id) as comment_count,
  (select jsonb_object_agg(t.emoji, t.n) from (
      select r.emoji, count(*) n from feed_reactions r
      where r.feed_item_id = fi.id group by r.emoji) t)                as reactions,
  exists (select 1 from feed_reactions r
          where r.feed_item_id = fi.id and r.manager_id = current_manager_id()) as reacted_by_me
from feed_items fi
left join managers m on m.id = fi.actor_manager_id;

create view v_feed_comments with (security_invoker = true) as
select c.id, c.feed_item_id, c.manager_id, m.display_name, m.avatar_url,
       c.body, c.created_at
from feed_comments c
join managers m on m.id = c.manager_id
order by c.created_at;

-- >>> 0008_feed_automation.sql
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

-- >>> 0011_feed_realtime.sql
-- =====================================================================
-- 0011_feed_realtime.sql  —  Realtime für Feed-Tabellen
-- Damit die App auf INSERT/UPDATE/DELETE an feed_items, feed_reactions
-- und feed_comments reagieren kann.
-- =====================================================================

do $$
begin
  alter publication supabase_realtime add table feed_items;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table feed_reactions;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table feed_comments;
exception when duplicate_object then null;
end $$;


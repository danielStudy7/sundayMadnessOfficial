-- =====================================================================
-- 0016_data_export.sql  —  Datenauskunft/-übertragbarkeit (Art. 15/20 DSGVO)
--
-- Liefert alle personenbezogenen Daten des angemeldeten Users als JSON.
-- security definer, weil der Export auch Zeilen erfassen muss, die der
-- User über die normalen RLS-Policies nicht einzeln lesen könnte (z.B.
-- Einladungen, die er selbst ausgesprochen hat, in Ligen die er verlassen
-- hat). Der Filter läuft strikt über auth.uid() bzw. den eigenen
-- manager-Datensatz — fremde Daten können nicht adressiert werden.
-- =====================================================================

create or replace function export_my_data()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
  mid uuid;
  result jsonb;
begin
  if uid is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;

  select id into mid from managers where user_id = uid limit 1;

  select jsonb_build_object(
    'export_version', 1,
    'exported_at', now(),
    'subject', jsonb_build_object(
      'user_id', uid,
      'manager_id', mid,
      'email', (select email from auth.users where id = uid),
      'email_confirmed_at', (select email_confirmed_at from auth.users where id = uid),
      'last_sign_in_at', (select last_sign_in_at from auth.users where id = uid),
      'created_at', (select created_at from auth.users where id = uid),
      'sign_in_providers', (
        select coalesce(jsonb_agg(distinct i.provider), '[]'::jsonb)
        from auth.identities i where i.user_id = uid
      )
    ),
    'profile', (
      select to_jsonb(p) from profiles p where p.id = uid
    ),
    'manager', (
      select to_jsonb(m) from managers m where m.id = mid
    ),
    'league_memberships', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', l.id,
        'league_name', l.name,
        'platform', l.platform,
        'role', lm.role,
        'joined_at', lm.joined_at
      ) order by lm.joined_at), '[]'::jsonb)
      from league_members lm
      join leagues l on l.id = lm.league_id
      where lm.manager_id = mid
    ),
    'leagues_created', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', l.id, 'name', l.name, 'created_at', l.created_at
      ) order by l.created_at), '[]'::jsonb)
      from leagues l where l.created_by = uid
    ),
    'invitations_sent', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', i.league_id,
        'email', i.email,
        'role', i.role,
        'status', i.status,
        'expires_at', i.expires_at,
        'created_at', i.created_at
      ) order by i.created_at), '[]'::jsonb)
      from invitations i where i.invited_by = uid
    ),
    'season_entries', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', s.league_id,
        'year', s.year,
        'points_for', se.points_for,
        'points_against', se.points_against,
        'wins', se.wins,
        'losses', se.losses,
        'ties', se.ties,
        'regular_season_rank', se.regular_season_rank,
        'final_rank', se.final_rank,
        'made_playoffs', se.made_playoffs
      ) order by s.year), '[]'::jsonb)
      from season_entries se
      join seasons s on s.id = se.season_id
      where se.manager_id = mid
    ),
    'matchups', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', s.league_id,
        'year', s.year,
        'week', m.week,
        'is_playoff', m.is_playoff,
        'is_final', m.is_final,
        'role', case when m.home_manager_id = mid then 'home' else 'away' end,
        'own_points', case when m.home_manager_id = mid
                           then m.home_points else m.away_points end,
        'opponent_points', case when m.home_manager_id = mid
                                then m.away_points else m.home_points end
      ) order by s.year, m.week), '[]'::jsonb)
      from matchups m
      join seasons s on s.id = m.season_id
      where mid in (m.home_manager_id, m.away_manager_id)
    ),
    'pickem_picks', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', s.league_id,
        'year', s.year,
        'week', m.week,
        'predicted_winner', w.display_name,
        'created_at', p.created_at,
        'updated_at', p.updated_at
      ) order by p.created_at), '[]'::jsonb)
      from pickem_picks p
      join matchups m on m.id = p.matchup_id
      join seasons  s on s.id = m.season_id
      join managers w on w.id = p.predicted_winner_id
      where p.manager_id = mid
    ),
    'trade_votes', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', s.league_id,
        'year', s.year,
        'trade_note', t.note,
        'voted_for', w.display_name,
        'comment', tv.comment,
        'created_at', tv.created_at
      ) order by tv.created_at), '[]'::jsonb)
      from trade_votes tv
      join trades  t on t.id = tv.trade_id
      join seasons s on s.id = t.season_id
      left join managers w on w.id = tv.winner_manager_id
      where tv.voter_manager_id = mid
    ),
    'feed_posts', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', f.league_id,
        'type', f.type,
        'title', f.title,
        'body', f.body,
        'image_url', f.image_url,
        'created_at', f.created_at
      ) order by f.created_at), '[]'::jsonb)
      from feed_items f where f.actor_manager_id = mid
    ),
    'feed_comments', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', f.league_id,
        'feed_title', f.title,
        'body', c.body,
        'created_at', c.created_at,
        'updated_at', c.updated_at
      ) order by c.created_at), '[]'::jsonb)
      from feed_comments c
      join feed_items f on f.id = c.feed_item_id
      where c.manager_id = mid
    ),
    'feed_reactions', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'league_id', f.league_id,
        'feed_title', f.title,
        'emoji', r.emoji,
        'created_at', r.created_at
      ) order by r.created_at), '[]'::jsonb)
      from feed_reactions r
      join feed_items f on f.id = r.feed_item_id
      where r.manager_id = mid
    ),
    'achievements', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'code', a.code,
        'name', a.name,
        'earned_at', ma.earned_at,
        'meta', ma.meta
      ) order by ma.earned_at), '[]'::jsonb)
      from manager_achievements ma
      join achievements a on a.id = ma.achievement_id
      where ma.manager_id = mid
    )
  ) into result;

  return result;
end;
$$;

revoke all on function export_my_data() from public, anon;
grant execute on function export_my_data() to authenticated;

comment on function export_my_data() is
  'Selbstauskunft nach Art. 15/20 DSGVO: alle personenbezogenen Daten des '
  'angemeldeten Users als JSON.';

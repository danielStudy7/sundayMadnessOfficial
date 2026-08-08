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

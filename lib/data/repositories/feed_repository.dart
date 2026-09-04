import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/feed_comment.dart';
import 'package:sunday_madness_official/data/models/feed_comment_view.dart';
import 'package:sunday_madness_official/data/models/feed_entry.dart';
import 'package:sunday_madness_official/data/models/feed_item.dart';
import 'package:sunday_madness_official/data/models/feed_reaction.dart';
import 'package:sunday_madness_official/data/repositories/supabase_repository_base.dart';

/// Table and view access for the league feed.
class FeedRepository with SupabaseRepositoryBase {
  FeedRepository({SupabaseClient? client}) : clientOverride = client;

  @override
  final SupabaseClient? clientOverride;

  static const int defaultPageSize = 20;

  /// Sacko ist aus der App entfernt, die DB-Trigger erzeugen die Items aber
  /// weiter: einmal als `type = 'sacko'`, einmal als Fakt des Tages mit
  /// `type = 'fact'` und `meta.category = 'sacko'`.
  static const String _sacko = 'sacko';

  static bool isVisible(FeedEntry entry) =>
      entry.type != _sacko && entry.meta?['category'] != _sacko;

  Future<List<FeedItem>> fetchItems(
    String leagueId, {
    String? type,
  }) async {
    var query = client.from('feed_items').select().eq('league_id', leagueId);
    if (type != null) {
      query = query.eq('type', type);
    }
    final rows = await query.order('created_at', ascending: false);
    return mapRows(rows).map(FeedItem.fromJson).toList(growable: false);
  }

  Future<FeedItem?> fetchItem(String id) async {
    final row =
        await client.from('feed_items').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return FeedItem.fromJson(Map<String, dynamic>.from(row));
  }

  Future<List<FeedReaction>> fetchReactions(String feedItemId) async {
    final rows = await client
        .from('feed_reactions')
        .select()
        .eq('feed_item_id', feedItemId);
    return mapRows(rows).map(FeedReaction.fromJson).toList(growable: false);
  }

  Future<List<FeedComment>> fetchComments(String feedItemId) async {
    final rows = await client
        .from('feed_comments')
        .select()
        .eq('feed_item_id', feedItemId)
        .order('created_at');
    return mapRows(rows).map(FeedComment.fromJson).toList(growable: false);
  }

  Future<List<FeedEntry>> fetchFeed(
    String leagueId, {
    String? type,
  }) async {
    var query = client
        .from('v_feed')
        .select()
        .eq('league_id', leagueId)
        .neq('type', _sacko);
    if (type != null) {
      query = query.eq('type', type);
    }
    final rows = await query.order('created_at', ascending: false);
    return mapRows(rows)
        .map(FeedEntry.fromJson)
        .where(isVisible)
        .toList(growable: false);
  }

  /// Chronologische Seite aus `v_feed` (neueste zuerst).
  ///
  /// [before] = Cursor: nur Einträge älter als dieser `created_at`.
  ///
  /// Liefert die Seite ungefiltert bis auf `type = 'sacko'`; der Aufrufer
  /// entfernt Sacko-Fakten via [isVisible], nachdem er `hasMore` bestimmt hat.
  Future<List<FeedEntry>> fetchFeedPage(
    String leagueId, {
    DateTime? before,
    int limit = defaultPageSize,
    String? type,
  }) async {
    var query = client
        .from('v_feed')
        .select()
        .eq('league_id', leagueId)
        .neq('type', _sacko);
    if (type != null) {
      query = query.eq('type', type);
    }
    if (before != null) {
      query = query.lt('created_at', before.toUtc().toIso8601String());
    }
    final rows =
        await query.order('created_at', ascending: false).limit(limit);
    return mapRows(rows).map(FeedEntry.fromJson).toList(growable: false);
  }

  /// Null auch für ausgeblendete Einträge — damit verwirft der Controller
  /// Sacko-Items aus Realtime-Inserts und entfernt sie aus der Liste.
  Future<FeedEntry?> fetchFeedEntry(String id) async {
    final row =
        await client.from('v_feed').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    final entry = FeedEntry.fromJson(Map<String, dynamic>.from(row));
    return isVisible(entry) ? entry : null;
  }

  Future<List<FeedCommentView>> fetchCommentViews(String feedItemId) async {
    final rows = await client
        .from('v_feed_comments')
        .select()
        .eq('feed_item_id', feedItemId)
        .order('created_at');
    return mapRows(rows).map(FeedCommentView.fromJson).toList(growable: false);
  }

  /// Eigene Reaktionen für die gegebenen Feed-Items: itemId → Emoji-Set.
  Future<Map<String, Set<String>>> fetchMyReactions({
    required String managerId,
    required List<String> feedItemIds,
  }) async {
    if (feedItemIds.isEmpty) {
      return const {};
    }

    final rows = await client
        .from('feed_reactions')
        .select('feed_item_id, emoji')
        .eq('manager_id', managerId)
        .inFilter('feed_item_id', feedItemIds);

    final result = <String, Set<String>>{};
    for (final row in mapRows(rows)) {
      final itemId = row['feed_item_id'] as String?;
      final emoji = row['emoji'] as String?;
      if (itemId == null || emoji == null) continue;
      result.putIfAbsent(itemId, () => <String>{}).add(emoji);
    }
    return result;
  }

  /// Nur `type = 'post'` — System-Items entstehen per DB-Trigger.
  Future<FeedEntry> createPost({
    required String leagueId,
    required String actorManagerId,
    required String title,
    String? body,
  }) async {
    final inserted = await client
        .from('feed_items')
        .insert({
          'league_id': leagueId,
          'type': 'post',
          'actor_manager_id': actorManagerId,
          'title': title,
          'body': body,
        })
        .select('id')
        .single();

    final id = inserted['id'] as String;
    final entry = await fetchFeedEntry(id);
    if (entry == null) {
      throw StateError('Feed-Eintrag $id nach Insert nicht in v_feed gefunden');
    }
    return entry;
  }

  Future<void> addReaction({
    required String feedItemId,
    required String managerId,
    required String emoji,
  }) async {
    await client.from('feed_reactions').insert({
      'feed_item_id': feedItemId,
      'manager_id': managerId,
      'emoji': emoji,
    });
  }

  Future<void> removeReaction({
    required String feedItemId,
    required String managerId,
    required String emoji,
  }) async {
    await client
        .from('feed_reactions')
        .delete()
        .eq('feed_item_id', feedItemId)
        .eq('manager_id', managerId)
        .eq('emoji', emoji);
  }

  Future<FeedCommentView> addComment({
    required String feedItemId,
    required String managerId,
    required String body,
  }) async {
    final inserted = await client
        .from('feed_comments')
        .insert({
          'feed_item_id': feedItemId,
          'manager_id': managerId,
          'body': body.trim(),
        })
        .select('id')
        .single();

    final id = inserted['id'] as String;
    final row = await client
        .from('v_feed_comments')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) {
      throw StateError('Kommentar $id nach Insert nicht in v_feed_comments');
    }
    return FeedCommentView.fromJson(Map<String, dynamic>.from(row));
  }

  /// Returns null when Realtime is unavailable (e.g. unit tests).
  RealtimeChannel? subscribeFeed({
    required String leagueId,
    required void Function(PostgresChangePayload payload) onFeedItem,
    required void Function(PostgresChangePayload payload) onReaction,
    required void Function(PostgresChangePayload payload) onComment,
  }) {
    final channel = client.channel('feed:$leagueId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'feed_items',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'league_id',
            value: leagueId,
          ),
          callback: onFeedItem,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'feed_reactions',
          callback: onReaction,
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'feed_comments',
          callback: onComment,
        )
        .subscribe();

    return channel;
  }

  Future<void> unsubscribe(RealtimeChannel channel) async {
    await client.removeChannel(channel);
  }
}

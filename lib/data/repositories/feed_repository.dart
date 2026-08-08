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
    var query = client.from('v_feed').select().eq('league_id', leagueId);
    if (type != null) {
      query = query.eq('type', type);
    }
    final rows = await query.order('created_at', ascending: false);
    return mapRows(rows).map(FeedEntry.fromJson).toList(growable: false);
  }

  Future<List<FeedCommentView>> fetchCommentViews(String feedItemId) async {
    final rows = await client
        .from('v_feed_comments')
        .select()
        .eq('feed_item_id', feedItemId)
        .order('created_at');
    return mapRows(rows).map(FeedCommentView.fromJson).toList(growable: false);
  }
}

import 'package:sunday_madness_official/data/models/feed_comment_view.dart';
import 'package:sunday_madness_official/data/models/feed_entry.dart';
import 'package:sunday_madness_official/data/repositories/feed_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Test-Double: leerer Feed ohne Netzwerkkontakt.
class FakeFeedRepository extends FeedRepository {
  FakeFeedRepository({this.entries = const []});

  final List<FeedEntry> entries;

  @override
  Future<List<FeedEntry>> fetchFeedPage(
    String leagueId, {
    DateTime? before,
    int limit = FeedRepository.defaultPageSize,
    String? type,
  }) async {
    return entries;
  }

  @override
  Future<Map<String, Set<String>>> fetchMyReactions({
    required String managerId,
    required List<String> feedItemIds,
  }) async {
    return const {};
  }

  @override
  RealtimeChannel? subscribeFeed({
    required String leagueId,
    required void Function(PostgresChangePayload payload) onFeedItem,
    required void Function(PostgresChangePayload payload) onReaction,
    required void Function(PostgresChangePayload payload) onComment,
  }) {
    return null;
  }

  @override
  Future<void> unsubscribe(RealtimeChannel channel) async {}

  @override
  Future<List<FeedCommentView>> fetchCommentViews(String feedItemId) async {
    return const [];
  }
}

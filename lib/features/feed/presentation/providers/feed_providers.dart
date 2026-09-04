import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sunday_madness_official/data/models/feed_comment_view.dart';
import 'package:sunday_madness_official/data/models/feed_entry.dart';
import 'package:sunday_madness_official/data/repositories/feed_repository.dart';
import 'package:sunday_madness_official/features/auth/presentation/providers/auth_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository();
});

/// Paginated feed + eigene Reaktionen für optimistisches UI.
class FeedPageState {
  const FeedPageState({
    required this.items,
    required this.myReactions,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  final List<FeedEntry> items;
  final Map<String, Set<String>> myReactions;
  final bool hasMore;
  final bool isLoadingMore;

  FeedPageState copyWith({
    List<FeedEntry>? items,
    Map<String, Set<String>>? myReactions,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return FeedPageState(
      items: items ?? this.items,
      myReactions: myReactions ?? this.myReactions,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final feedControllerProvider = AsyncNotifierProvider.autoDispose
    .family<FeedController, FeedPageState, String>(FeedController.new);

class FeedController
    extends AutoDisposeFamilyAsyncNotifier<FeedPageState, String> {
  FeedRepository get _repo => ref.read(feedRepositoryProvider);

  String get _leagueId => arg;

  RealtimeChannel? _channel;
  Timer? _reactionDebounce;
  final _pendingReactionRefresh = <String>{};

  @override
  Future<FeedPageState> build(String leagueId) async {
    ref.watch(currentUserProvider);

    ref.onDispose(() {
      _reactionDebounce?.cancel();
      final channel = _channel;
      _channel = null;
      if (channel != null) {
        unawaited(_repo.unsubscribe(channel));
      }
    });

    final page = await _loadPage();
    // Realtime ist optional — fehlende Publication/Channel darf den Feed
    // nicht blockieren.
    try {
      _subscribe();
    } on Object {
      // ignore: feed bleibt lesbar ohne Live-Updates
    }
    return page;
  }

  Future<FeedPageState> _loadPage({DateTime? before}) async {
    final page = await _repo.fetchFeedPage(
      _leagueId,
      before: before,
      limit: FeedRepository.defaultPageSize,
    );
    final items = page.where(FeedRepository.isVisible).toList(growable: false);
    final myReactions = await _loadMyReactions(items);
    return FeedPageState(
      items: items,
      myReactions: myReactions,
      hasMore: page.length >= FeedRepository.defaultPageSize,
    );
  }

  Future<Map<String, Set<String>>> _loadMyReactions(
    List<FeedEntry> items,
  ) async {
    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null || items.isEmpty) {
      return const {};
    }
    try {
      return await _repo.fetchMyReactions(
        managerId: managerId,
        feedItemIds: items.map((e) => e.id).toList(growable: false),
      );
    } on Object {
      // Reaktionen sind optional für die Erstansicht.
      return const {};
    }
  }

  void _subscribe() {
    _channel = _repo.subscribeFeed(
      leagueId: _leagueId,
      onFeedItem: (payload) {
        unawaited(_handleFeedItemChange(payload));
      },
      onReaction: (payload) {
        final itemId = _recordId(payload, 'feed_item_id');
        if (itemId != null) {
          _scheduleItemRefresh(itemId);
        }
      },
      onComment: (payload) {
        final itemId = _recordId(payload, 'feed_item_id');
        if (itemId != null) {
          _scheduleItemRefresh(itemId);
        }
      },
    );
  }

  String? _recordId(PostgresChangePayload payload, String column) {
    final newVal = payload.newRecord[column];
    if (newVal is String) return newVal;
    final oldVal = payload.oldRecord[column];
    if (oldVal is String) return oldVal;
    return null;
  }

  Future<void> _handleFeedItemChange(PostgresChangePayload payload) async {
    final current = state.valueOrNull;
    if (current == null) return;

    switch (payload.eventType) {
      case PostgresChangeEvent.insert:
        final id = payload.newRecord['id'] as String?;
        if (id == null) return;
        if (current.items.any((e) => e.id == id)) return;
        final entry = await _repo.fetchFeedEntry(id);
        if (entry == null) return;
        final latest = state.valueOrNull;
        if (latest == null) return;
        state = AsyncData(
          latest.copyWith(
            items: [entry, ...latest.items],
            myReactions: {
              ...latest.myReactions,
              if (!latest.myReactions.containsKey(entry.id)) entry.id: {},
            },
          ),
        );
      case PostgresChangeEvent.update:
        final id = payload.newRecord['id'] as String?;
        if (id != null) await _refreshItem(id);
      case PostgresChangeEvent.delete:
        final id = payload.oldRecord['id'] as String?;
        if (id == null) return;
        final latest = state.valueOrNull;
        if (latest == null) return;
        final reactions = Map<String, Set<String>>.from(latest.myReactions)
          ..remove(id);
        state = AsyncData(
          latest.copyWith(
            items: latest.items.where((e) => e.id != id).toList(),
            myReactions: reactions,
          ),
        );
      case PostgresChangeEvent.all:
        break;
    }
  }

  void _scheduleItemRefresh(String feedItemId) {
    final current = state.valueOrNull;
    if (current == null) return;
    if (!current.items.any((e) => e.id == feedItemId)) return;

    _pendingReactionRefresh.add(feedItemId);
    _reactionDebounce?.cancel();
    _reactionDebounce = Timer(const Duration(milliseconds: 250), () {
      final ids = List<String>.from(_pendingReactionRefresh);
      _pendingReactionRefresh.clear();
      for (final id in ids) {
        unawaited(_refreshItem(id));
      }
    });
  }

  Future<void> _refreshItem(String feedItemId) async {
    final entry = await _repo.fetchFeedEntry(feedItemId);
    final current = state.valueOrNull;
    if (current == null) return;

    if (entry == null) {
      final reactions = Map<String, Set<String>>.from(current.myReactions)
        ..remove(feedItemId);
      state = AsyncData(
        current.copyWith(
          items: current.items.where((e) => e.id != feedItemId).toList(),
          myReactions: reactions,
        ),
      );
      return;
    }

    final managerId = await ref.read(currentManagerIdProvider.future);
    var myForItem = current.myReactions[feedItemId] ?? const <String>{};
    if (managerId != null) {
      final fresh = await _repo.fetchMyReactions(
        managerId: managerId,
        feedItemIds: [feedItemId],
      );
      myForItem = fresh[feedItemId] ?? const <String>{};
    }

    final items = current.items
        .map((e) => e.id == feedItemId ? entry : e)
        .toList(growable: false);
    state = AsyncData(
      current.copyWith(
        items: items,
        myReactions: {
          ...current.myReactions,
          feedItemId: Set<String>.from(myForItem),
        },
      ),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadPage);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }
    if (current.items.isEmpty) return;

    final cursor = current.items.last.created_at;
    if (cursor == null) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await _repo.fetchFeedPage(
        _leagueId,
        before: cursor,
        limit: FeedRepository.defaultPageSize,
      );
      final more = page.where(FeedRepository.isVisible).toList(growable: false);
      final extraReactions = await _loadMyReactions(more);
      final latest = state.valueOrNull ?? current;
      final seen = latest.items.map((e) => e.id).toSet();
      final appended = more.where((e) => seen.add(e.id)).toList();
      state = AsyncData(
        latest.copyWith(
          items: [...latest.items, ...appended],
          myReactions: {...latest.myReactions, ...extraReactions},
          hasMore: page.length >= FeedRepository.defaultPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(latest.copyWith(isLoadingMore: false));
      rethrow;
    }
  }

  Future<void> createPost(String text) async {
    final parts = FeedMessages.splitPostText(text);
    if (parts.title.isEmpty) {
      throw ArgumentError(FeedMessages.composeEmpty);
    }

    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null) {
      throw StateError('Kein Manager-Profil');
    }

    final entry = await _repo.createPost(
      leagueId: _leagueId,
      actorManagerId: managerId,
      title: parts.title,
      body: parts.body,
    );

    final current = state.valueOrNull;
    if (current == null) {
      await refresh();
      return;
    }
    if (current.items.any((e) => e.id == entry.id)) return;

    state = AsyncData(
      current.copyWith(
        items: [entry, ...current.items],
        myReactions: {...current.myReactions, entry.id: <String>{}},
      ),
    );
  }

  Future<void> toggleReaction({
    required String feedItemId,
    required String emoji,
  }) async {
    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null) return;

    final current = state.valueOrNull;
    if (current == null) return;

    final index = current.items.indexWhere((e) => e.id == feedItemId);
    if (index < 0) return;

    final entry = current.items[index];
    final mine = Set<String>.from(
      current.myReactions[feedItemId] ?? const <String>{},
    );
    final isActive = mine.contains(emoji);

    final optimistic = _withReactionDelta(
      entry,
      emoji: emoji,
      delta: isActive ? -1 : 1,
      reactedByMe: isActive ? mine.length > 1 : true,
    );
    final nextMine = Set<String>.from(mine);
    if (isActive) {
      nextMine.remove(emoji);
    } else {
      nextMine.add(emoji);
    }

    final nextItems = [...current.items];
    nextItems[index] = optimistic;
    state = AsyncData(
      current.copyWith(
        items: nextItems,
        myReactions: {...current.myReactions, feedItemId: nextMine},
      ),
    );

    try {
      if (isActive) {
        await _repo.removeReaction(
          feedItemId: feedItemId,
          managerId: managerId,
          emoji: emoji,
        );
      } else {
        await _repo.addReaction(
          feedItemId: feedItemId,
          managerId: managerId,
          emoji: emoji,
        );
      }
    } catch (_) {
      // Rollback
      final rollback = state.valueOrNull;
      if (rollback == null) rethrow;
      final rollbackItems = [...rollback.items];
      final ri = rollbackItems.indexWhere((e) => e.id == feedItemId);
      if (ri >= 0) {
        rollbackItems[ri] = entry;
      }
      state = AsyncData(
        rollback.copyWith(
          items: rollbackItems,
          myReactions: {...rollback.myReactions, feedItemId: mine},
        ),
      );
      rethrow;
    }
  }

  Future<void> incrementCommentCount(String feedItemId) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final index = current.items.indexWhere((e) => e.id == feedItemId);
    if (index < 0) return;
    final entry = current.items[index];
    final nextItems = [...current.items];
    nextItems[index] = entry.copyWith(comment_count: entry.comment_count + 1);
    state = AsyncData(current.copyWith(items: nextItems));
  }

  FeedEntry _withReactionDelta(
    FeedEntry entry, {
    required String emoji,
    required int delta,
    required bool reactedByMe,
  }) {
    final reactions = Map<String, dynamic>.from(entry.reactions ?? const {});
    final next = FeedMessages.reactionCount(entry, emoji) + delta;
    if (next <= 0) {
      reactions.remove(emoji);
    } else {
      reactions[emoji] = next;
    }
    final total = (entry.reaction_count + delta).clamp(0, 1 << 30);
    return entry.copyWith(
      reactions: reactions.isEmpty ? null : reactions,
      reaction_count: total,
      reacted_by_me: reactedByMe,
    );
  }
}

final feedCommentsProvider = FutureProvider.autoDispose
    .family<List<FeedCommentView>, String>((ref, feedItemId) async {
  ref.watch(currentUserProvider);
  return ref.watch(feedRepositoryProvider).fetchCommentViews(feedItemId);
});

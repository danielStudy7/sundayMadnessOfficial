import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/data/models/feed_comment_view.dart';
import 'package:sunday_madness_official/features/feed/presentation/providers/feed_providers.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/relative_time.dart';
import 'package:sunday_madness_official/features/leagues/presentation/providers/leagues_providers.dart';
import 'package:sunday_madness_official/shared/widgets/app_loading.dart';

/// Kommentar-Sheet zu einem Feed-Item (`v_feed_comments` / `feed_comments`).
class FeedCommentsSheet extends ConsumerStatefulWidget {
  const FeedCommentsSheet({
    required this.leagueId,
    required this.feedItemId,
    required this.title,
    super.key,
  });

  final String leagueId;
  final String feedItemId;
  final String title;

  static Future<void> show(
    BuildContext context, {
    required String leagueId,
    required String feedItemId,
    required String title,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final height = MediaQuery.sizeOf(context).height * 0.85;
        return SizedBox(
          height: height,
          child: FeedCommentsSheet(
            leagueId: leagueId,
            feedItemId: feedItemId,
            title: title,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<FeedCommentsSheet> createState() => _FeedCommentsSheetState();
}

class _FeedCommentsSheetState extends ConsumerState<FeedCommentsSheet> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  var _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    final managerId = await ref.read(currentManagerIdProvider.future);
    if (managerId == null) return;

    setState(() => _sending = true);
    try {
      await ref.read(feedRepositoryProvider).addComment(
            feedItemId: widget.feedItemId,
            managerId: managerId,
            body: text,
          );
      _controller.clear();
      ref.invalidate(feedCommentsProvider(widget.feedItemId));
      await ref
          .read(feedControllerProvider(widget.leagueId).notifier)
          .incrementCommentCount(widget.feedItemId);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(FeedMessages.commentError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final commentsAsync = ref.watch(feedCommentsProvider(widget.feedItemId));
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Schließen',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    FeedMessages.commentsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              widget.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: commentsAsync.when(
              loading: () => const AppLoadingView(),
              error: (_, _) => Center(
                child: TextButton(
                  onPressed: () =>
                      ref.invalidate(feedCommentsProvider(widget.feedItemId)),
                  child: const Text(FeedMessages.retry),
                ),
              ),
              data: (comments) {
                if (comments.isEmpty) {
                  return Center(
                    child: Text(
                      FeedMessages.commentEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: comments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _CommentTile(comment: comments[index]),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: FeedMessages.commentHint,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const AppLoadingIndicator.small()
                      : const Icon(Icons.send),
                  tooltip: FeedMessages.commentSubmit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final FeedCommentView comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = comment.display_name.isEmpty
        ? '?'
        : comment.display_name.substring(0, 1).toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundImage: comment.avatar_url == null
              ? null
              : NetworkImage(comment.avatar_url!),
          child: Text(initial),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      comment.display_name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (comment.created_at != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      relativeTime(comment.created_at!),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(comment.body, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

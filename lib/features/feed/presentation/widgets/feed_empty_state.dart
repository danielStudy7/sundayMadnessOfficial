import 'package:flutter/material.dart';
import 'package:sunday_madness_official/features/feed/presentation/utils/feed_messages.dart';
import 'package:sunday_madness_official/shared/widgets/app_empty_state.dart';

class FeedEmptyState extends StatelessWidget {
  const FeedEmptyState({this.onPost, super.key});

  final VoidCallback? onPost;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        AppEmptyState(
          title: FeedMessages.emptyTitle,
          body: FeedMessages.emptyBody,
          actions: [
            if (onPost != null)
              FilledButton(
                onPressed: onPost,
                child: const Text(FeedMessages.composeSubmit),
              ),
          ],
        ),
      ],
    );
  }
}

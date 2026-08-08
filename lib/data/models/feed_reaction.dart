// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_reaction.freezed.dart';
part 'feed_reaction.g.dart';

@freezed
abstract class FeedReaction with _$FeedReaction {
  const factory FeedReaction({
    required String id,
    required String feed_item_id,
    required String manager_id,
    required String emoji,
    DateTime? created_at,
  }) = _FeedReaction;

  factory FeedReaction.fromJson(Map<String, dynamic> json) =>
      _$FeedReactionFromJson(json);
}

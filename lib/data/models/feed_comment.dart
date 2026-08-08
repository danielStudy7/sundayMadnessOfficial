// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_comment.freezed.dart';
part 'feed_comment.g.dart';

@freezed
abstract class FeedComment with _$FeedComment {
  const factory FeedComment({
    required String id,
    required String feed_item_id,
    required String manager_id,
    required String body,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _FeedComment;

  factory FeedComment.fromJson(Map<String, dynamic> json) =>
      _$FeedCommentFromJson(json);
}

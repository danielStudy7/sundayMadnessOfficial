// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_comment_view.freezed.dart';
part 'feed_comment_view.g.dart';

@freezed
abstract class FeedCommentView with _$FeedCommentView {
  const factory FeedCommentView({
    required String id,
    required String feed_item_id,
    required String manager_id,
    required String display_name,
    String? avatar_url,
    required String body,
    DateTime? created_at,
  }) = _FeedCommentView;

  factory FeedCommentView.fromJson(Map<String, dynamic> json) =>
      _$FeedCommentViewFromJson(json);
}

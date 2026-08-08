// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_item.freezed.dart';
part 'feed_item.g.dart';

@freezed
abstract class FeedItem with _$FeedItem {
  const factory FeedItem({
    required String id,
    required String league_id,
    String? season_id,
    required String type,
    String? actor_manager_id,
    required String title,
    String? body,
    String? image_url,
    Map<String, dynamic>? meta,
    String? ref_id,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _FeedItem;

  factory FeedItem.fromJson(Map<String, dynamic> json) =>
      _$FeedItemFromJson(json);
}

// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'feed_entry.freezed.dart';
part 'feed_entry.g.dart';

@freezed
abstract class FeedEntry with _$FeedEntry {
  const factory FeedEntry({
    required String id,
    required String league_id,
    String? season_id,
    required String type,
    required String title,
    String? body,
    String? image_url,
    Map<String, dynamic>? meta,
    String? ref_id,
    DateTime? created_at,
    String? actor_manager_id,
    String? actor_name,
    String? actor_avatar,
    @NumIntConverter() required int reaction_count,
    @NumIntConverter() required int comment_count,
    Map<String, dynamic>? reactions,
    @Default(false) bool reacted_by_me,
  }) = _FeedEntry;

  factory FeedEntry.fromJson(Map<String, dynamic> json) =>
      _$FeedEntryFromJson(json);
}

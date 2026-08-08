// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedEntry _$FeedEntryFromJson(Map<String, dynamic> json) => _FeedEntry(
  id: json['id'] as String,
  league_id: json['league_id'] as String,
  season_id: json['season_id'] as String?,
  type: json['type'] as String,
  title: json['title'] as String,
  body: json['body'] as String?,
  image_url: json['image_url'] as String?,
  meta: json['meta'] as Map<String, dynamic>?,
  ref_id: json['ref_id'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  actor_manager_id: json['actor_manager_id'] as String?,
  actor_name: json['actor_name'] as String?,
  actor_avatar: json['actor_avatar'] as String?,
  reaction_count: const NumIntConverter().fromJson(json['reaction_count']),
  comment_count: const NumIntConverter().fromJson(json['comment_count']),
  reactions: json['reactions'] as Map<String, dynamic>?,
  reacted_by_me: json['reacted_by_me'] as bool? ?? false,
);

Map<String, dynamic> _$FeedEntryToJson(_FeedEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'league_id': instance.league_id,
      'season_id': instance.season_id,
      'type': instance.type,
      'title': instance.title,
      'body': instance.body,
      'image_url': instance.image_url,
      'meta': instance.meta,
      'ref_id': instance.ref_id,
      'created_at': instance.created_at?.toIso8601String(),
      'actor_manager_id': instance.actor_manager_id,
      'actor_name': instance.actor_name,
      'actor_avatar': instance.actor_avatar,
      'reaction_count': const NumIntConverter().toJson(instance.reaction_count),
      'comment_count': const NumIntConverter().toJson(instance.comment_count),
      'reactions': instance.reactions,
      'reacted_by_me': instance.reacted_by_me,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedItem _$FeedItemFromJson(Map<String, dynamic> json) => _FeedItem(
  id: json['id'] as String,
  league_id: json['league_id'] as String,
  season_id: json['season_id'] as String?,
  type: json['type'] as String,
  actor_manager_id: json['actor_manager_id'] as String?,
  title: json['title'] as String,
  body: json['body'] as String?,
  image_url: json['image_url'] as String?,
  meta: json['meta'] as Map<String, dynamic>?,
  ref_id: json['ref_id'] as String?,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$FeedItemToJson(_FeedItem instance) => <String, dynamic>{
  'id': instance.id,
  'league_id': instance.league_id,
  'season_id': instance.season_id,
  'type': instance.type,
  'actor_manager_id': instance.actor_manager_id,
  'title': instance.title,
  'body': instance.body,
  'image_url': instance.image_url,
  'meta': instance.meta,
  'ref_id': instance.ref_id,
  'created_at': instance.created_at?.toIso8601String(),
  'updated_at': instance.updated_at?.toIso8601String(),
};

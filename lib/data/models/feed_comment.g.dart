// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedComment _$FeedCommentFromJson(Map<String, dynamic> json) => _FeedComment(
  id: json['id'] as String,
  feed_item_id: json['feed_item_id'] as String,
  manager_id: json['manager_id'] as String,
  body: json['body'] as String,
  created_at: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updated_at: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$FeedCommentToJson(_FeedComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'feed_item_id': instance.feed_item_id,
      'manager_id': instance.manager_id,
      'body': instance.body,
      'created_at': instance.created_at?.toIso8601String(),
      'updated_at': instance.updated_at?.toIso8601String(),
    };

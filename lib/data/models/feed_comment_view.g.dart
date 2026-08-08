// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_comment_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedCommentView _$FeedCommentViewFromJson(Map<String, dynamic> json) =>
    _FeedCommentView(
      id: json['id'] as String,
      feed_item_id: json['feed_item_id'] as String,
      manager_id: json['manager_id'] as String,
      display_name: json['display_name'] as String,
      avatar_url: json['avatar_url'] as String?,
      body: json['body'] as String,
      created_at: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FeedCommentViewToJson(_FeedCommentView instance) =>
    <String, dynamic>{
      'id': instance.id,
      'feed_item_id': instance.feed_item_id,
      'manager_id': instance.manager_id,
      'display_name': instance.display_name,
      'avatar_url': instance.avatar_url,
      'body': instance.body,
      'created_at': instance.created_at?.toIso8601String(),
    };

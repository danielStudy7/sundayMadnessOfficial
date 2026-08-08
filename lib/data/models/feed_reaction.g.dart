// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_reaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FeedReaction _$FeedReactionFromJson(Map<String, dynamic> json) =>
    _FeedReaction(
      id: json['id'] as String,
      feed_item_id: json['feed_item_id'] as String,
      manager_id: json['manager_id'] as String,
      emoji: json['emoji'] as String,
      created_at: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FeedReactionToJson(_FeedReaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'feed_item_id': instance.feed_item_id,
      'manager_id': instance.manager_id,
      'emoji': instance.emoji,
      'created_at': instance.created_at?.toIso8601String(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedEntry {

 String get id; String get league_id; String? get season_id; String get type; String get title; String? get body; String? get image_url; Map<String, dynamic>? get meta; String? get ref_id; DateTime? get created_at; String? get actor_manager_id; String? get actor_name; String? get actor_avatar;@NumIntConverter() int get reaction_count;@NumIntConverter() int get comment_count; Map<String, dynamic>? get reactions; bool get reacted_by_me;
/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedEntryCopyWith<FeedEntry> get copyWith => _$FeedEntryCopyWithImpl<FeedEntry>(this as FeedEntry, _$identity);

  /// Serializes this FeedEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image_url, image_url) || other.image_url == image_url)&&const DeepCollectionEquality().equals(other.meta, meta)&&(identical(other.ref_id, ref_id) || other.ref_id == ref_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.actor_manager_id, actor_manager_id) || other.actor_manager_id == actor_manager_id)&&(identical(other.actor_name, actor_name) || other.actor_name == actor_name)&&(identical(other.actor_avatar, actor_avatar) || other.actor_avatar == actor_avatar)&&(identical(other.reaction_count, reaction_count) || other.reaction_count == reaction_count)&&(identical(other.comment_count, comment_count) || other.comment_count == comment_count)&&const DeepCollectionEquality().equals(other.reactions, reactions)&&(identical(other.reacted_by_me, reacted_by_me) || other.reacted_by_me == reacted_by_me));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,season_id,type,title,body,image_url,const DeepCollectionEquality().hash(meta),ref_id,created_at,actor_manager_id,actor_name,actor_avatar,reaction_count,comment_count,const DeepCollectionEquality().hash(reactions),reacted_by_me);

@override
String toString() {
  return 'FeedEntry(id: $id, league_id: $league_id, season_id: $season_id, type: $type, title: $title, body: $body, image_url: $image_url, meta: $meta, ref_id: $ref_id, created_at: $created_at, actor_manager_id: $actor_manager_id, actor_name: $actor_name, actor_avatar: $actor_avatar, reaction_count: $reaction_count, comment_count: $comment_count, reactions: $reactions, reacted_by_me: $reacted_by_me)';
}


}

/// @nodoc
abstract mixin class $FeedEntryCopyWith<$Res>  {
  factory $FeedEntryCopyWith(FeedEntry value, $Res Function(FeedEntry) _then) = _$FeedEntryCopyWithImpl;
@useResult
$Res call({
 String id, String league_id, String? season_id, String type, String title, String? body, String? image_url, Map<String, dynamic>? meta, String? ref_id, DateTime? created_at, String? actor_manager_id, String? actor_name, String? actor_avatar,@NumIntConverter() int reaction_count,@NumIntConverter() int comment_count, Map<String, dynamic>? reactions, bool reacted_by_me
});




}
/// @nodoc
class _$FeedEntryCopyWithImpl<$Res>
    implements $FeedEntryCopyWith<$Res> {
  _$FeedEntryCopyWithImpl(this._self, this._then);

  final FeedEntry _self;
  final $Res Function(FeedEntry) _then;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? league_id = null,Object? season_id = freezed,Object? type = null,Object? title = null,Object? body = freezed,Object? image_url = freezed,Object? meta = freezed,Object? ref_id = freezed,Object? created_at = freezed,Object? actor_manager_id = freezed,Object? actor_name = freezed,Object? actor_avatar = freezed,Object? reaction_count = null,Object? comment_count = null,Object? reactions = freezed,Object? reacted_by_me = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,image_url: freezed == image_url ? _self.image_url : image_url // ignore: cast_nullable_to_non_nullable
as String?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ref_id: freezed == ref_id ? _self.ref_id : ref_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,actor_manager_id: freezed == actor_manager_id ? _self.actor_manager_id : actor_manager_id // ignore: cast_nullable_to_non_nullable
as String?,actor_name: freezed == actor_name ? _self.actor_name : actor_name // ignore: cast_nullable_to_non_nullable
as String?,actor_avatar: freezed == actor_avatar ? _self.actor_avatar : actor_avatar // ignore: cast_nullable_to_non_nullable
as String?,reaction_count: null == reaction_count ? _self.reaction_count : reaction_count // ignore: cast_nullable_to_non_nullable
as int,comment_count: null == comment_count ? _self.comment_count : comment_count // ignore: cast_nullable_to_non_nullable
as int,reactions: freezed == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reacted_by_me: null == reacted_by_me ? _self.reacted_by_me : reacted_by_me // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedEntry].
extension FeedEntryPatterns on FeedEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedEntry value)  $default,){
final _that = this;
switch (_that) {
case _FeedEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String league_id,  String? season_id,  String type,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  String? actor_manager_id,  String? actor_name,  String? actor_avatar, @NumIntConverter()  int reaction_count, @NumIntConverter()  int comment_count,  Map<String, dynamic>? reactions,  bool reacted_by_me)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.actor_manager_id,_that.actor_name,_that.actor_avatar,_that.reaction_count,_that.comment_count,_that.reactions,_that.reacted_by_me);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String league_id,  String? season_id,  String type,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  String? actor_manager_id,  String? actor_name,  String? actor_avatar, @NumIntConverter()  int reaction_count, @NumIntConverter()  int comment_count,  Map<String, dynamic>? reactions,  bool reacted_by_me)  $default,) {final _that = this;
switch (_that) {
case _FeedEntry():
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.actor_manager_id,_that.actor_name,_that.actor_avatar,_that.reaction_count,_that.comment_count,_that.reactions,_that.reacted_by_me);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String league_id,  String? season_id,  String type,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  String? actor_manager_id,  String? actor_name,  String? actor_avatar, @NumIntConverter()  int reaction_count, @NumIntConverter()  int comment_count,  Map<String, dynamic>? reactions,  bool reacted_by_me)?  $default,) {final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.actor_manager_id,_that.actor_name,_that.actor_avatar,_that.reaction_count,_that.comment_count,_that.reactions,_that.reacted_by_me);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedEntry implements FeedEntry {
  const _FeedEntry({required this.id, required this.league_id, this.season_id, required this.type, required this.title, this.body, this.image_url, final  Map<String, dynamic>? meta, this.ref_id, this.created_at, this.actor_manager_id, this.actor_name, this.actor_avatar, @NumIntConverter() required this.reaction_count, @NumIntConverter() required this.comment_count, final  Map<String, dynamic>? reactions, this.reacted_by_me = false}): _meta = meta,_reactions = reactions;
  factory _FeedEntry.fromJson(Map<String, dynamic> json) => _$FeedEntryFromJson(json);

@override final  String id;
@override final  String league_id;
@override final  String? season_id;
@override final  String type;
@override final  String title;
@override final  String? body;
@override final  String? image_url;
 final  Map<String, dynamic>? _meta;
@override Map<String, dynamic>? get meta {
  final value = _meta;
  if (value == null) return null;
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? ref_id;
@override final  DateTime? created_at;
@override final  String? actor_manager_id;
@override final  String? actor_name;
@override final  String? actor_avatar;
@override@NumIntConverter() final  int reaction_count;
@override@NumIntConverter() final  int comment_count;
 final  Map<String, dynamic>? _reactions;
@override Map<String, dynamic>? get reactions {
  final value = _reactions;
  if (value == null) return null;
  if (_reactions is EqualUnmodifiableMapView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey() final  bool reacted_by_me;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedEntryCopyWith<_FeedEntry> get copyWith => __$FeedEntryCopyWithImpl<_FeedEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image_url, image_url) || other.image_url == image_url)&&const DeepCollectionEquality().equals(other._meta, _meta)&&(identical(other.ref_id, ref_id) || other.ref_id == ref_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.actor_manager_id, actor_manager_id) || other.actor_manager_id == actor_manager_id)&&(identical(other.actor_name, actor_name) || other.actor_name == actor_name)&&(identical(other.actor_avatar, actor_avatar) || other.actor_avatar == actor_avatar)&&(identical(other.reaction_count, reaction_count) || other.reaction_count == reaction_count)&&(identical(other.comment_count, comment_count) || other.comment_count == comment_count)&&const DeepCollectionEquality().equals(other._reactions, _reactions)&&(identical(other.reacted_by_me, reacted_by_me) || other.reacted_by_me == reacted_by_me));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,season_id,type,title,body,image_url,const DeepCollectionEquality().hash(_meta),ref_id,created_at,actor_manager_id,actor_name,actor_avatar,reaction_count,comment_count,const DeepCollectionEquality().hash(_reactions),reacted_by_me);

@override
String toString() {
  return 'FeedEntry(id: $id, league_id: $league_id, season_id: $season_id, type: $type, title: $title, body: $body, image_url: $image_url, meta: $meta, ref_id: $ref_id, created_at: $created_at, actor_manager_id: $actor_manager_id, actor_name: $actor_name, actor_avatar: $actor_avatar, reaction_count: $reaction_count, comment_count: $comment_count, reactions: $reactions, reacted_by_me: $reacted_by_me)';
}


}

/// @nodoc
abstract mixin class _$FeedEntryCopyWith<$Res> implements $FeedEntryCopyWith<$Res> {
  factory _$FeedEntryCopyWith(_FeedEntry value, $Res Function(_FeedEntry) _then) = __$FeedEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String league_id, String? season_id, String type, String title, String? body, String? image_url, Map<String, dynamic>? meta, String? ref_id, DateTime? created_at, String? actor_manager_id, String? actor_name, String? actor_avatar,@NumIntConverter() int reaction_count,@NumIntConverter() int comment_count, Map<String, dynamic>? reactions, bool reacted_by_me
});




}
/// @nodoc
class __$FeedEntryCopyWithImpl<$Res>
    implements _$FeedEntryCopyWith<$Res> {
  __$FeedEntryCopyWithImpl(this._self, this._then);

  final _FeedEntry _self;
  final $Res Function(_FeedEntry) _then;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? league_id = null,Object? season_id = freezed,Object? type = null,Object? title = null,Object? body = freezed,Object? image_url = freezed,Object? meta = freezed,Object? ref_id = freezed,Object? created_at = freezed,Object? actor_manager_id = freezed,Object? actor_name = freezed,Object? actor_avatar = freezed,Object? reaction_count = null,Object? comment_count = null,Object? reactions = freezed,Object? reacted_by_me = null,}) {
  return _then(_FeedEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,image_url: freezed == image_url ? _self.image_url : image_url // ignore: cast_nullable_to_non_nullable
as String?,meta: freezed == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ref_id: freezed == ref_id ? _self.ref_id : ref_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,actor_manager_id: freezed == actor_manager_id ? _self.actor_manager_id : actor_manager_id // ignore: cast_nullable_to_non_nullable
as String?,actor_name: freezed == actor_name ? _self.actor_name : actor_name // ignore: cast_nullable_to_non_nullable
as String?,actor_avatar: freezed == actor_avatar ? _self.actor_avatar : actor_avatar // ignore: cast_nullable_to_non_nullable
as String?,reaction_count: null == reaction_count ? _self.reaction_count : reaction_count // ignore: cast_nullable_to_non_nullable
as int,comment_count: null == comment_count ? _self.comment_count : comment_count // ignore: cast_nullable_to_non_nullable
as int,reactions: freezed == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reacted_by_me: null == reacted_by_me ? _self.reacted_by_me : reacted_by_me // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

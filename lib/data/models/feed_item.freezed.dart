// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedItem {

 String get id; String get league_id; String? get season_id; String get type; String? get actor_manager_id; String get title; String? get body; String? get image_url; Map<String, dynamic>? get meta; String? get ref_id; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of FeedItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedItemCopyWith<FeedItem> get copyWith => _$FeedItemCopyWithImpl<FeedItem>(this as FeedItem, _$identity);

  /// Serializes this FeedItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedItem&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.type, type) || other.type == type)&&(identical(other.actor_manager_id, actor_manager_id) || other.actor_manager_id == actor_manager_id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image_url, image_url) || other.image_url == image_url)&&const DeepCollectionEquality().equals(other.meta, meta)&&(identical(other.ref_id, ref_id) || other.ref_id == ref_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,season_id,type,actor_manager_id,title,body,image_url,const DeepCollectionEquality().hash(meta),ref_id,created_at,updated_at);

@override
String toString() {
  return 'FeedItem(id: $id, league_id: $league_id, season_id: $season_id, type: $type, actor_manager_id: $actor_manager_id, title: $title, body: $body, image_url: $image_url, meta: $meta, ref_id: $ref_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $FeedItemCopyWith<$Res>  {
  factory $FeedItemCopyWith(FeedItem value, $Res Function(FeedItem) _then) = _$FeedItemCopyWithImpl;
@useResult
$Res call({
 String id, String league_id, String? season_id, String type, String? actor_manager_id, String title, String? body, String? image_url, Map<String, dynamic>? meta, String? ref_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$FeedItemCopyWithImpl<$Res>
    implements $FeedItemCopyWith<$Res> {
  _$FeedItemCopyWithImpl(this._self, this._then);

  final FeedItem _self;
  final $Res Function(FeedItem) _then;

/// Create a copy of FeedItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? league_id = null,Object? season_id = freezed,Object? type = null,Object? actor_manager_id = freezed,Object? title = null,Object? body = freezed,Object? image_url = freezed,Object? meta = freezed,Object? ref_id = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,actor_manager_id: freezed == actor_manager_id ? _self.actor_manager_id : actor_manager_id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,image_url: freezed == image_url ? _self.image_url : image_url // ignore: cast_nullable_to_non_nullable
as String?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ref_id: freezed == ref_id ? _self.ref_id : ref_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedItem].
extension FeedItemPatterns on FeedItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedItem value)  $default,){
final _that = this;
switch (_that) {
case _FeedItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedItem value)?  $default,){
final _that = this;
switch (_that) {
case _FeedItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String league_id,  String? season_id,  String type,  String? actor_manager_id,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedItem() when $default != null:
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.actor_manager_id,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String league_id,  String? season_id,  String type,  String? actor_manager_id,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _FeedItem():
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.actor_manager_id,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String league_id,  String? season_id,  String type,  String? actor_manager_id,  String title,  String? body,  String? image_url,  Map<String, dynamic>? meta,  String? ref_id,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _FeedItem() when $default != null:
return $default(_that.id,_that.league_id,_that.season_id,_that.type,_that.actor_manager_id,_that.title,_that.body,_that.image_url,_that.meta,_that.ref_id,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedItem implements FeedItem {
  const _FeedItem({required this.id, required this.league_id, this.season_id, required this.type, this.actor_manager_id, required this.title, this.body, this.image_url, final  Map<String, dynamic>? meta, this.ref_id, this.created_at, this.updated_at}): _meta = meta;
  factory _FeedItem.fromJson(Map<String, dynamic> json) => _$FeedItemFromJson(json);

@override final  String id;
@override final  String league_id;
@override final  String? season_id;
@override final  String type;
@override final  String? actor_manager_id;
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
@override final  DateTime? updated_at;

/// Create a copy of FeedItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedItemCopyWith<_FeedItem> get copyWith => __$FeedItemCopyWithImpl<_FeedItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedItem&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.type, type) || other.type == type)&&(identical(other.actor_manager_id, actor_manager_id) || other.actor_manager_id == actor_manager_id)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.image_url, image_url) || other.image_url == image_url)&&const DeepCollectionEquality().equals(other._meta, _meta)&&(identical(other.ref_id, ref_id) || other.ref_id == ref_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,season_id,type,actor_manager_id,title,body,image_url,const DeepCollectionEquality().hash(_meta),ref_id,created_at,updated_at);

@override
String toString() {
  return 'FeedItem(id: $id, league_id: $league_id, season_id: $season_id, type: $type, actor_manager_id: $actor_manager_id, title: $title, body: $body, image_url: $image_url, meta: $meta, ref_id: $ref_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$FeedItemCopyWith<$Res> implements $FeedItemCopyWith<$Res> {
  factory _$FeedItemCopyWith(_FeedItem value, $Res Function(_FeedItem) _then) = __$FeedItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String league_id, String? season_id, String type, String? actor_manager_id, String title, String? body, String? image_url, Map<String, dynamic>? meta, String? ref_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$FeedItemCopyWithImpl<$Res>
    implements _$FeedItemCopyWith<$Res> {
  __$FeedItemCopyWithImpl(this._self, this._then);

  final _FeedItem _self;
  final $Res Function(_FeedItem) _then;

/// Create a copy of FeedItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? league_id = null,Object? season_id = freezed,Object? type = null,Object? actor_manager_id = freezed,Object? title = null,Object? body = freezed,Object? image_url = freezed,Object? meta = freezed,Object? ref_id = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_FeedItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,actor_manager_id: freezed == actor_manager_id ? _self.actor_manager_id : actor_manager_id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,image_url: freezed == image_url ? _self.image_url : image_url // ignore: cast_nullable_to_non_nullable
as String?,meta: freezed == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,ref_id: freezed == ref_id ? _self.ref_id : ref_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_comment_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedCommentView {

 String get id; String get feed_item_id; String get manager_id; String get display_name; String? get avatar_url; String get body; DateTime? get created_at;
/// Create a copy of FeedCommentView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedCommentViewCopyWith<FeedCommentView> get copyWith => _$FeedCommentViewCopyWithImpl<FeedCommentView>(this as FeedCommentView, _$identity);

  /// Serializes this FeedCommentView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedCommentView&&(identical(other.id, id) || other.id == id)&&(identical(other.feed_item_id, feed_item_id) || other.feed_item_id == feed_item_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.avatar_url, avatar_url) || other.avatar_url == avatar_url)&&(identical(other.body, body) || other.body == body)&&(identical(other.created_at, created_at) || other.created_at == created_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feed_item_id,manager_id,display_name,avatar_url,body,created_at);

@override
String toString() {
  return 'FeedCommentView(id: $id, feed_item_id: $feed_item_id, manager_id: $manager_id, display_name: $display_name, avatar_url: $avatar_url, body: $body, created_at: $created_at)';
}


}

/// @nodoc
abstract mixin class $FeedCommentViewCopyWith<$Res>  {
  factory $FeedCommentViewCopyWith(FeedCommentView value, $Res Function(FeedCommentView) _then) = _$FeedCommentViewCopyWithImpl;
@useResult
$Res call({
 String id, String feed_item_id, String manager_id, String display_name, String? avatar_url, String body, DateTime? created_at
});




}
/// @nodoc
class _$FeedCommentViewCopyWithImpl<$Res>
    implements $FeedCommentViewCopyWith<$Res> {
  _$FeedCommentViewCopyWithImpl(this._self, this._then);

  final FeedCommentView _self;
  final $Res Function(FeedCommentView) _then;

/// Create a copy of FeedCommentView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? feed_item_id = null,Object? manager_id = null,Object? display_name = null,Object? avatar_url = freezed,Object? body = null,Object? created_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feed_item_id: null == feed_item_id ? _self.feed_item_id : feed_item_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,avatar_url: freezed == avatar_url ? _self.avatar_url : avatar_url // ignore: cast_nullable_to_non_nullable
as String?,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedCommentView].
extension FeedCommentViewPatterns on FeedCommentView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedCommentView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedCommentView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedCommentView value)  $default,){
final _that = this;
switch (_that) {
case _FeedCommentView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedCommentView value)?  $default,){
final _that = this;
switch (_that) {
case _FeedCommentView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String feed_item_id,  String manager_id,  String display_name,  String? avatar_url,  String body,  DateTime? created_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedCommentView() when $default != null:
return $default(_that.id,_that.feed_item_id,_that.manager_id,_that.display_name,_that.avatar_url,_that.body,_that.created_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String feed_item_id,  String manager_id,  String display_name,  String? avatar_url,  String body,  DateTime? created_at)  $default,) {final _that = this;
switch (_that) {
case _FeedCommentView():
return $default(_that.id,_that.feed_item_id,_that.manager_id,_that.display_name,_that.avatar_url,_that.body,_that.created_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String feed_item_id,  String manager_id,  String display_name,  String? avatar_url,  String body,  DateTime? created_at)?  $default,) {final _that = this;
switch (_that) {
case _FeedCommentView() when $default != null:
return $default(_that.id,_that.feed_item_id,_that.manager_id,_that.display_name,_that.avatar_url,_that.body,_that.created_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedCommentView implements FeedCommentView {
  const _FeedCommentView({required this.id, required this.feed_item_id, required this.manager_id, required this.display_name, this.avatar_url, required this.body, this.created_at});
  factory _FeedCommentView.fromJson(Map<String, dynamic> json) => _$FeedCommentViewFromJson(json);

@override final  String id;
@override final  String feed_item_id;
@override final  String manager_id;
@override final  String display_name;
@override final  String? avatar_url;
@override final  String body;
@override final  DateTime? created_at;

/// Create a copy of FeedCommentView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedCommentViewCopyWith<_FeedCommentView> get copyWith => __$FeedCommentViewCopyWithImpl<_FeedCommentView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedCommentViewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedCommentView&&(identical(other.id, id) || other.id == id)&&(identical(other.feed_item_id, feed_item_id) || other.feed_item_id == feed_item_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.avatar_url, avatar_url) || other.avatar_url == avatar_url)&&(identical(other.body, body) || other.body == body)&&(identical(other.created_at, created_at) || other.created_at == created_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,feed_item_id,manager_id,display_name,avatar_url,body,created_at);

@override
String toString() {
  return 'FeedCommentView(id: $id, feed_item_id: $feed_item_id, manager_id: $manager_id, display_name: $display_name, avatar_url: $avatar_url, body: $body, created_at: $created_at)';
}


}

/// @nodoc
abstract mixin class _$FeedCommentViewCopyWith<$Res> implements $FeedCommentViewCopyWith<$Res> {
  factory _$FeedCommentViewCopyWith(_FeedCommentView value, $Res Function(_FeedCommentView) _then) = __$FeedCommentViewCopyWithImpl;
@override @useResult
$Res call({
 String id, String feed_item_id, String manager_id, String display_name, String? avatar_url, String body, DateTime? created_at
});




}
/// @nodoc
class __$FeedCommentViewCopyWithImpl<$Res>
    implements _$FeedCommentViewCopyWith<$Res> {
  __$FeedCommentViewCopyWithImpl(this._self, this._then);

  final _FeedCommentView _self;
  final $Res Function(_FeedCommentView) _then;

/// Create a copy of FeedCommentView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? feed_item_id = null,Object? manager_id = null,Object? display_name = null,Object? avatar_url = freezed,Object? body = null,Object? created_at = freezed,}) {
  return _then(_FeedCommentView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,feed_item_id: null == feed_item_id ? _self.feed_item_id : feed_item_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,avatar_url: freezed == avatar_url ? _self.avatar_url : avatar_url // ignore: cast_nullable_to_non_nullable
as String?,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

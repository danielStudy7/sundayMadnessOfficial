// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trophy_room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TrophyRoom {

 String get manager_id; String get display_name;@NumIntConverter() int get championships;@NumIntConverter() int get runner_ups;@NumIntConverter() int get toilet_bowls;@NumIntConverter() int get regular_season_titles;
/// Create a copy of TrophyRoom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrophyRoomCopyWith<TrophyRoom> get copyWith => _$TrophyRoomCopyWithImpl<TrophyRoom>(this as TrophyRoom, _$identity);

  /// Serializes this TrophyRoom to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrophyRoom&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.championships, championships) || other.championships == championships)&&(identical(other.runner_ups, runner_ups) || other.runner_ups == runner_ups)&&(identical(other.toilet_bowls, toilet_bowls) || other.toilet_bowls == toilet_bowls)&&(identical(other.regular_season_titles, regular_season_titles) || other.regular_season_titles == regular_season_titles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,championships,runner_ups,toilet_bowls,regular_season_titles);

@override
String toString() {
  return 'TrophyRoom(manager_id: $manager_id, display_name: $display_name, championships: $championships, runner_ups: $runner_ups, toilet_bowls: $toilet_bowls, regular_season_titles: $regular_season_titles)';
}


}

/// @nodoc
abstract mixin class $TrophyRoomCopyWith<$Res>  {
  factory $TrophyRoomCopyWith(TrophyRoom value, $Res Function(TrophyRoom) _then) = _$TrophyRoomCopyWithImpl;
@useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int championships,@NumIntConverter() int runner_ups,@NumIntConverter() int toilet_bowls,@NumIntConverter() int regular_season_titles
});




}
/// @nodoc
class _$TrophyRoomCopyWithImpl<$Res>
    implements $TrophyRoomCopyWith<$Res> {
  _$TrophyRoomCopyWithImpl(this._self, this._then);

  final TrophyRoom _self;
  final $Res Function(TrophyRoom) _then;

/// Create a copy of TrophyRoom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? display_name = null,Object? championships = null,Object? runner_ups = null,Object? toilet_bowls = null,Object? regular_season_titles = null,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,runner_ups: null == runner_ups ? _self.runner_ups : runner_ups // ignore: cast_nullable_to_non_nullable
as int,toilet_bowls: null == toilet_bowls ? _self.toilet_bowls : toilet_bowls // ignore: cast_nullable_to_non_nullable
as int,regular_season_titles: null == regular_season_titles ? _self.regular_season_titles : regular_season_titles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TrophyRoom].
extension TrophyRoomPatterns on TrophyRoom {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrophyRoom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrophyRoom() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrophyRoom value)  $default,){
final _that = this;
switch (_that) {
case _TrophyRoom():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrophyRoom value)?  $default,){
final _that = this;
switch (_that) {
case _TrophyRoom() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumIntConverter()  int runner_ups, @NumIntConverter()  int toilet_bowls, @NumIntConverter()  int regular_season_titles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrophyRoom() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.championships,_that.runner_ups,_that.toilet_bowls,_that.regular_season_titles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumIntConverter()  int runner_ups, @NumIntConverter()  int toilet_bowls, @NumIntConverter()  int regular_season_titles)  $default,) {final _that = this;
switch (_that) {
case _TrophyRoom():
return $default(_that.manager_id,_that.display_name,_that.championships,_that.runner_ups,_that.toilet_bowls,_that.regular_season_titles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumIntConverter()  int runner_ups, @NumIntConverter()  int toilet_bowls, @NumIntConverter()  int regular_season_titles)?  $default,) {final _that = this;
switch (_that) {
case _TrophyRoom() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.championships,_that.runner_ups,_that.toilet_bowls,_that.regular_season_titles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TrophyRoom implements TrophyRoom {
  const _TrophyRoom({required this.manager_id, required this.display_name, @NumIntConverter() required this.championships, @NumIntConverter() required this.runner_ups, @NumIntConverter() required this.toilet_bowls, @NumIntConverter() required this.regular_season_titles});
  factory _TrophyRoom.fromJson(Map<String, dynamic> json) => _$TrophyRoomFromJson(json);

@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int championships;
@override@NumIntConverter() final  int runner_ups;
@override@NumIntConverter() final  int toilet_bowls;
@override@NumIntConverter() final  int regular_season_titles;

/// Create a copy of TrophyRoom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrophyRoomCopyWith<_TrophyRoom> get copyWith => __$TrophyRoomCopyWithImpl<_TrophyRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrophyRoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrophyRoom&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.championships, championships) || other.championships == championships)&&(identical(other.runner_ups, runner_ups) || other.runner_ups == runner_ups)&&(identical(other.toilet_bowls, toilet_bowls) || other.toilet_bowls == toilet_bowls)&&(identical(other.regular_season_titles, regular_season_titles) || other.regular_season_titles == regular_season_titles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,championships,runner_ups,toilet_bowls,regular_season_titles);

@override
String toString() {
  return 'TrophyRoom(manager_id: $manager_id, display_name: $display_name, championships: $championships, runner_ups: $runner_ups, toilet_bowls: $toilet_bowls, regular_season_titles: $regular_season_titles)';
}


}

/// @nodoc
abstract mixin class _$TrophyRoomCopyWith<$Res> implements $TrophyRoomCopyWith<$Res> {
  factory _$TrophyRoomCopyWith(_TrophyRoom value, $Res Function(_TrophyRoom) _then) = __$TrophyRoomCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int championships,@NumIntConverter() int runner_ups,@NumIntConverter() int toilet_bowls,@NumIntConverter() int regular_season_titles
});




}
/// @nodoc
class __$TrophyRoomCopyWithImpl<$Res>
    implements _$TrophyRoomCopyWith<$Res> {
  __$TrophyRoomCopyWithImpl(this._self, this._then);

  final _TrophyRoom _self;
  final $Res Function(_TrophyRoom) _then;

/// Create a copy of TrophyRoom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? display_name = null,Object? championships = null,Object? runner_ups = null,Object? toilet_bowls = null,Object? regular_season_titles = null,}) {
  return _then(_TrophyRoom(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,runner_ups: null == runner_ups ? _self.runner_ups : runner_ups // ignore: cast_nullable_to_non_nullable
as int,toilet_bowls: null == toilet_bowls ? _self.toilet_bowls : toilet_bowls // ignore: cast_nullable_to_non_nullable
as int,regular_season_titles: null == regular_season_titles ? _self.regular_season_titles : regular_season_titles // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

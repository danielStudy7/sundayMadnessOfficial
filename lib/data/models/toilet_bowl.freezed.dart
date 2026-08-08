// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'toilet_bowl.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ToiletBowl {

 String get manager_id; String get display_name;@NumIntConverter() int get last_places;@NumIntNullableConverter() int? get best_finish;@NumDoubleNullableConverter() double? get avg_finish;
/// Create a copy of ToiletBowl
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToiletBowlCopyWith<ToiletBowl> get copyWith => _$ToiletBowlCopyWithImpl<ToiletBowl>(this as ToiletBowl, _$identity);

  /// Serializes this ToiletBowl to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToiletBowl&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.last_places, last_places) || other.last_places == last_places)&&(identical(other.best_finish, best_finish) || other.best_finish == best_finish)&&(identical(other.avg_finish, avg_finish) || other.avg_finish == avg_finish));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,last_places,best_finish,avg_finish);

@override
String toString() {
  return 'ToiletBowl(manager_id: $manager_id, display_name: $display_name, last_places: $last_places, best_finish: $best_finish, avg_finish: $avg_finish)';
}


}

/// @nodoc
abstract mixin class $ToiletBowlCopyWith<$Res>  {
  factory $ToiletBowlCopyWith(ToiletBowl value, $Res Function(ToiletBowl) _then) = _$ToiletBowlCopyWithImpl;
@useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int last_places,@NumIntNullableConverter() int? best_finish,@NumDoubleNullableConverter() double? avg_finish
});




}
/// @nodoc
class _$ToiletBowlCopyWithImpl<$Res>
    implements $ToiletBowlCopyWith<$Res> {
  _$ToiletBowlCopyWithImpl(this._self, this._then);

  final ToiletBowl _self;
  final $Res Function(ToiletBowl) _then;

/// Create a copy of ToiletBowl
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? display_name = null,Object? last_places = null,Object? best_finish = freezed,Object? avg_finish = freezed,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,last_places: null == last_places ? _self.last_places : last_places // ignore: cast_nullable_to_non_nullable
as int,best_finish: freezed == best_finish ? _self.best_finish : best_finish // ignore: cast_nullable_to_non_nullable
as int?,avg_finish: freezed == avg_finish ? _self.avg_finish : avg_finish // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ToiletBowl].
extension ToiletBowlPatterns on ToiletBowl {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToiletBowl value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToiletBowl() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToiletBowl value)  $default,){
final _that = this;
switch (_that) {
case _ToiletBowl():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToiletBowl value)?  $default,){
final _that = this;
switch (_that) {
case _ToiletBowl() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int last_places, @NumIntNullableConverter()  int? best_finish, @NumDoubleNullableConverter()  double? avg_finish)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToiletBowl() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.last_places,_that.best_finish,_that.avg_finish);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int last_places, @NumIntNullableConverter()  int? best_finish, @NumDoubleNullableConverter()  double? avg_finish)  $default,) {final _that = this;
switch (_that) {
case _ToiletBowl():
return $default(_that.manager_id,_that.display_name,_that.last_places,_that.best_finish,_that.avg_finish);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String display_name, @NumIntConverter()  int last_places, @NumIntNullableConverter()  int? best_finish, @NumDoubleNullableConverter()  double? avg_finish)?  $default,) {final _that = this;
switch (_that) {
case _ToiletBowl() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.last_places,_that.best_finish,_that.avg_finish);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ToiletBowl implements ToiletBowl {
  const _ToiletBowl({required this.manager_id, required this.display_name, @NumIntConverter() required this.last_places, @NumIntNullableConverter() this.best_finish, @NumDoubleNullableConverter() this.avg_finish});
  factory _ToiletBowl.fromJson(Map<String, dynamic> json) => _$ToiletBowlFromJson(json);

@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int last_places;
@override@NumIntNullableConverter() final  int? best_finish;
@override@NumDoubleNullableConverter() final  double? avg_finish;

/// Create a copy of ToiletBowl
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToiletBowlCopyWith<_ToiletBowl> get copyWith => __$ToiletBowlCopyWithImpl<_ToiletBowl>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ToiletBowlToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToiletBowl&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.last_places, last_places) || other.last_places == last_places)&&(identical(other.best_finish, best_finish) || other.best_finish == best_finish)&&(identical(other.avg_finish, avg_finish) || other.avg_finish == avg_finish));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,last_places,best_finish,avg_finish);

@override
String toString() {
  return 'ToiletBowl(manager_id: $manager_id, display_name: $display_name, last_places: $last_places, best_finish: $best_finish, avg_finish: $avg_finish)';
}


}

/// @nodoc
abstract mixin class _$ToiletBowlCopyWith<$Res> implements $ToiletBowlCopyWith<$Res> {
  factory _$ToiletBowlCopyWith(_ToiletBowl value, $Res Function(_ToiletBowl) _then) = __$ToiletBowlCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int last_places,@NumIntNullableConverter() int? best_finish,@NumDoubleNullableConverter() double? avg_finish
});




}
/// @nodoc
class __$ToiletBowlCopyWithImpl<$Res>
    implements _$ToiletBowlCopyWith<$Res> {
  __$ToiletBowlCopyWithImpl(this._self, this._then);

  final _ToiletBowl _self;
  final $Res Function(_ToiletBowl) _then;

/// Create a copy of ToiletBowl
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? display_name = null,Object? last_places = null,Object? best_finish = freezed,Object? avg_finish = freezed,}) {
  return _then(_ToiletBowl(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,last_places: null == last_places ? _self.last_places : last_places // ignore: cast_nullable_to_non_nullable
as int,best_finish: freezed == best_finish ? _self.best_finish : best_finish // ignore: cast_nullable_to_non_nullable
as int?,avg_finish: freezed == avg_finish ? _self.avg_finish : avg_finish // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

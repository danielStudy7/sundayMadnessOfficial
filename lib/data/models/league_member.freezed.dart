// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'league_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeagueMember {

 String get league_id; String get manager_id; String get role; DateTime? get joined_at;
/// Create a copy of LeagueMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeagueMemberCopyWith<LeagueMember> get copyWith => _$LeagueMemberCopyWithImpl<LeagueMember>(this as LeagueMember, _$identity);

  /// Serializes this LeagueMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeagueMember&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.role, role) || other.role == role)&&(identical(other.joined_at, joined_at) || other.joined_at == joined_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,league_id,manager_id,role,joined_at);

@override
String toString() {
  return 'LeagueMember(league_id: $league_id, manager_id: $manager_id, role: $role, joined_at: $joined_at)';
}


}

/// @nodoc
abstract mixin class $LeagueMemberCopyWith<$Res>  {
  factory $LeagueMemberCopyWith(LeagueMember value, $Res Function(LeagueMember) _then) = _$LeagueMemberCopyWithImpl;
@useResult
$Res call({
 String league_id, String manager_id, String role, DateTime? joined_at
});




}
/// @nodoc
class _$LeagueMemberCopyWithImpl<$Res>
    implements $LeagueMemberCopyWith<$Res> {
  _$LeagueMemberCopyWithImpl(this._self, this._then);

  final LeagueMember _self;
  final $Res Function(LeagueMember) _then;

/// Create a copy of LeagueMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? league_id = null,Object? manager_id = null,Object? role = null,Object? joined_at = freezed,}) {
  return _then(_self.copyWith(
league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joined_at: freezed == joined_at ? _self.joined_at : joined_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [LeagueMember].
extension LeagueMemberPatterns on LeagueMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeagueMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeagueMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeagueMember value)  $default,){
final _that = this;
switch (_that) {
case _LeagueMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeagueMember value)?  $default,){
final _that = this;
switch (_that) {
case _LeagueMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String league_id,  String manager_id,  String role,  DateTime? joined_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeagueMember() when $default != null:
return $default(_that.league_id,_that.manager_id,_that.role,_that.joined_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String league_id,  String manager_id,  String role,  DateTime? joined_at)  $default,) {final _that = this;
switch (_that) {
case _LeagueMember():
return $default(_that.league_id,_that.manager_id,_that.role,_that.joined_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String league_id,  String manager_id,  String role,  DateTime? joined_at)?  $default,) {final _that = this;
switch (_that) {
case _LeagueMember() when $default != null:
return $default(_that.league_id,_that.manager_id,_that.role,_that.joined_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LeagueMember implements LeagueMember {
  const _LeagueMember({required this.league_id, required this.manager_id, required this.role, this.joined_at});
  factory _LeagueMember.fromJson(Map<String, dynamic> json) => _$LeagueMemberFromJson(json);

@override final  String league_id;
@override final  String manager_id;
@override final  String role;
@override final  DateTime? joined_at;

/// Create a copy of LeagueMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeagueMemberCopyWith<_LeagueMember> get copyWith => __$LeagueMemberCopyWithImpl<_LeagueMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LeagueMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeagueMember&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.role, role) || other.role == role)&&(identical(other.joined_at, joined_at) || other.joined_at == joined_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,league_id,manager_id,role,joined_at);

@override
String toString() {
  return 'LeagueMember(league_id: $league_id, manager_id: $manager_id, role: $role, joined_at: $joined_at)';
}


}

/// @nodoc
abstract mixin class _$LeagueMemberCopyWith<$Res> implements $LeagueMemberCopyWith<$Res> {
  factory _$LeagueMemberCopyWith(_LeagueMember value, $Res Function(_LeagueMember) _then) = __$LeagueMemberCopyWithImpl;
@override @useResult
$Res call({
 String league_id, String manager_id, String role, DateTime? joined_at
});




}
/// @nodoc
class __$LeagueMemberCopyWithImpl<$Res>
    implements _$LeagueMemberCopyWith<$Res> {
  __$LeagueMemberCopyWithImpl(this._self, this._then);

  final _LeagueMember _self;
  final $Res Function(_LeagueMember) _then;

/// Create a copy of LeagueMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? league_id = null,Object? manager_id = null,Object? role = null,Object? joined_at = freezed,}) {
  return _then(_LeagueMember(
league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joined_at: freezed == joined_at ? _self.joined_at : joined_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pickem_pick.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PickemPick {

 String get id; String get matchup_id; String get manager_id; String get predicted_winner_id; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of PickemPick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickemPickCopyWith<PickemPick> get copyWith => _$PickemPickCopyWithImpl<PickemPick>(this as PickemPick, _$identity);

  /// Serializes this PickemPick to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickemPick&&(identical(other.id, id) || other.id == id)&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.predicted_winner_id, predicted_winner_id) || other.predicted_winner_id == predicted_winner_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,matchup_id,manager_id,predicted_winner_id,created_at,updated_at);

@override
String toString() {
  return 'PickemPick(id: $id, matchup_id: $matchup_id, manager_id: $manager_id, predicted_winner_id: $predicted_winner_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $PickemPickCopyWith<$Res>  {
  factory $PickemPickCopyWith(PickemPick value, $Res Function(PickemPick) _then) = _$PickemPickCopyWithImpl;
@useResult
$Res call({
 String id, String matchup_id, String manager_id, String predicted_winner_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$PickemPickCopyWithImpl<$Res>
    implements $PickemPickCopyWith<$Res> {
  _$PickemPickCopyWithImpl(this._self, this._then);

  final PickemPick _self;
  final $Res Function(PickemPick) _then;

/// Create a copy of PickemPick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? matchup_id = null,Object? manager_id = null,Object? predicted_winner_id = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,predicted_winner_id: null == predicted_winner_id ? _self.predicted_winner_id : predicted_winner_id // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickemPick].
extension PickemPickPatterns on PickemPick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickemPick value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickemPick() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickemPick value)  $default,){
final _that = this;
switch (_that) {
case _PickemPick():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickemPick value)?  $default,){
final _that = this;
switch (_that) {
case _PickemPick() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String matchup_id,  String manager_id,  String predicted_winner_id,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickemPick() when $default != null:
return $default(_that.id,_that.matchup_id,_that.manager_id,_that.predicted_winner_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String matchup_id,  String manager_id,  String predicted_winner_id,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _PickemPick():
return $default(_that.id,_that.matchup_id,_that.manager_id,_that.predicted_winner_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String matchup_id,  String manager_id,  String predicted_winner_id,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _PickemPick() when $default != null:
return $default(_that.id,_that.matchup_id,_that.manager_id,_that.predicted_winner_id,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PickemPick implements PickemPick {
  const _PickemPick({required this.id, required this.matchup_id, required this.manager_id, required this.predicted_winner_id, this.created_at, this.updated_at});
  factory _PickemPick.fromJson(Map<String, dynamic> json) => _$PickemPickFromJson(json);

@override final  String id;
@override final  String matchup_id;
@override final  String manager_id;
@override final  String predicted_winner_id;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of PickemPick
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickemPickCopyWith<_PickemPick> get copyWith => __$PickemPickCopyWithImpl<_PickemPick>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PickemPickToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickemPick&&(identical(other.id, id) || other.id == id)&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.predicted_winner_id, predicted_winner_id) || other.predicted_winner_id == predicted_winner_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,matchup_id,manager_id,predicted_winner_id,created_at,updated_at);

@override
String toString() {
  return 'PickemPick(id: $id, matchup_id: $matchup_id, manager_id: $manager_id, predicted_winner_id: $predicted_winner_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$PickemPickCopyWith<$Res> implements $PickemPickCopyWith<$Res> {
  factory _$PickemPickCopyWith(_PickemPick value, $Res Function(_PickemPick) _then) = __$PickemPickCopyWithImpl;
@override @useResult
$Res call({
 String id, String matchup_id, String manager_id, String predicted_winner_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$PickemPickCopyWithImpl<$Res>
    implements _$PickemPickCopyWith<$Res> {
  __$PickemPickCopyWithImpl(this._self, this._then);

  final _PickemPick _self;
  final $Res Function(_PickemPick) _then;

/// Create a copy of PickemPick
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? matchup_id = null,Object? manager_id = null,Object? predicted_winner_id = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_PickemPick(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,predicted_winner_id: null == predicted_winner_id ? _self.predicted_winner_id : predicted_winner_id // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

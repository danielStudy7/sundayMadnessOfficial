// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pickem_standing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PickemStanding {

 String get season_id; String get manager_id; String get display_name;@NumIntConverter() int get picks_graded;@NumIntConverter() int get correct;@NumDoubleNullableConverter() double? get accuracy_pct;
/// Create a copy of PickemStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickemStandingCopyWith<PickemStanding> get copyWith => _$PickemStandingCopyWithImpl<PickemStanding>(this as PickemStanding, _$identity);

  /// Serializes this PickemStanding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickemStanding&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.picks_graded, picks_graded) || other.picks_graded == picks_graded)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.accuracy_pct, accuracy_pct) || other.accuracy_pct == accuracy_pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,display_name,picks_graded,correct,accuracy_pct);

@override
String toString() {
  return 'PickemStanding(season_id: $season_id, manager_id: $manager_id, display_name: $display_name, picks_graded: $picks_graded, correct: $correct, accuracy_pct: $accuracy_pct)';
}


}

/// @nodoc
abstract mixin class $PickemStandingCopyWith<$Res>  {
  factory $PickemStandingCopyWith(PickemStanding value, $Res Function(PickemStanding) _then) = _$PickemStandingCopyWithImpl;
@useResult
$Res call({
 String season_id, String manager_id, String display_name,@NumIntConverter() int picks_graded,@NumIntConverter() int correct,@NumDoubleNullableConverter() double? accuracy_pct
});




}
/// @nodoc
class _$PickemStandingCopyWithImpl<$Res>
    implements $PickemStandingCopyWith<$Res> {
  _$PickemStandingCopyWithImpl(this._self, this._then);

  final PickemStanding _self;
  final $Res Function(PickemStanding) _then;

/// Create a copy of PickemStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season_id = null,Object? manager_id = null,Object? display_name = null,Object? picks_graded = null,Object? correct = null,Object? accuracy_pct = freezed,}) {
  return _then(_self.copyWith(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,picks_graded: null == picks_graded ? _self.picks_graded : picks_graded // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,accuracy_pct: freezed == accuracy_pct ? _self.accuracy_pct : accuracy_pct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickemStanding].
extension PickemStandingPatterns on PickemStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickemStanding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickemStanding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickemStanding value)  $default,){
final _that = this;
switch (_that) {
case _PickemStanding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickemStanding value)?  $default,){
final _that = this;
switch (_that) {
case _PickemStanding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season_id,  String manager_id,  String display_name, @NumIntConverter()  int picks_graded, @NumIntConverter()  int correct, @NumDoubleNullableConverter()  double? accuracy_pct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickemStanding() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.display_name,_that.picks_graded,_that.correct,_that.accuracy_pct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season_id,  String manager_id,  String display_name, @NumIntConverter()  int picks_graded, @NumIntConverter()  int correct, @NumDoubleNullableConverter()  double? accuracy_pct)  $default,) {final _that = this;
switch (_that) {
case _PickemStanding():
return $default(_that.season_id,_that.manager_id,_that.display_name,_that.picks_graded,_that.correct,_that.accuracy_pct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season_id,  String manager_id,  String display_name, @NumIntConverter()  int picks_graded, @NumIntConverter()  int correct, @NumDoubleNullableConverter()  double? accuracy_pct)?  $default,) {final _that = this;
switch (_that) {
case _PickemStanding() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.display_name,_that.picks_graded,_that.correct,_that.accuracy_pct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PickemStanding implements PickemStanding {
  const _PickemStanding({required this.season_id, required this.manager_id, required this.display_name, @NumIntConverter() required this.picks_graded, @NumIntConverter() required this.correct, @NumDoubleNullableConverter() this.accuracy_pct});
  factory _PickemStanding.fromJson(Map<String, dynamic> json) => _$PickemStandingFromJson(json);

@override final  String season_id;
@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int picks_graded;
@override@NumIntConverter() final  int correct;
@override@NumDoubleNullableConverter() final  double? accuracy_pct;

/// Create a copy of PickemStanding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickemStandingCopyWith<_PickemStanding> get copyWith => __$PickemStandingCopyWithImpl<_PickemStanding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PickemStandingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickemStanding&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.picks_graded, picks_graded) || other.picks_graded == picks_graded)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.accuracy_pct, accuracy_pct) || other.accuracy_pct == accuracy_pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,display_name,picks_graded,correct,accuracy_pct);

@override
String toString() {
  return 'PickemStanding(season_id: $season_id, manager_id: $manager_id, display_name: $display_name, picks_graded: $picks_graded, correct: $correct, accuracy_pct: $accuracy_pct)';
}


}

/// @nodoc
abstract mixin class _$PickemStandingCopyWith<$Res> implements $PickemStandingCopyWith<$Res> {
  factory _$PickemStandingCopyWith(_PickemStanding value, $Res Function(_PickemStanding) _then) = __$PickemStandingCopyWithImpl;
@override @useResult
$Res call({
 String season_id, String manager_id, String display_name,@NumIntConverter() int picks_graded,@NumIntConverter() int correct,@NumDoubleNullableConverter() double? accuracy_pct
});




}
/// @nodoc
class __$PickemStandingCopyWithImpl<$Res>
    implements _$PickemStandingCopyWith<$Res> {
  __$PickemStandingCopyWithImpl(this._self, this._then);

  final _PickemStanding _self;
  final $Res Function(_PickemStanding) _then;

/// Create a copy of PickemStanding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season_id = null,Object? manager_id = null,Object? display_name = null,Object? picks_graded = null,Object? correct = null,Object? accuracy_pct = freezed,}) {
  return _then(_PickemStanding(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,picks_graded: null == picks_graded ? _self.picks_graded : picks_graded // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,accuracy_pct: freezed == accuracy_pct ? _self.accuracy_pct : accuracy_pct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

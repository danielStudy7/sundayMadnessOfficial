// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pickem_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PickemResult {

 String get pick_id; String get matchup_id; String get season_id;@NumIntConverter() int get week; String get manager_id; String get predicted_winner_id; String? get actual_winner_id; bool? get is_correct;
/// Create a copy of PickemResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PickemResultCopyWith<PickemResult> get copyWith => _$PickemResultCopyWithImpl<PickemResult>(this as PickemResult, _$identity);

  /// Serializes this PickemResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PickemResult&&(identical(other.pick_id, pick_id) || other.pick_id == pick_id)&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.predicted_winner_id, predicted_winner_id) || other.predicted_winner_id == predicted_winner_id)&&(identical(other.actual_winner_id, actual_winner_id) || other.actual_winner_id == actual_winner_id)&&(identical(other.is_correct, is_correct) || other.is_correct == is_correct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pick_id,matchup_id,season_id,week,manager_id,predicted_winner_id,actual_winner_id,is_correct);

@override
String toString() {
  return 'PickemResult(pick_id: $pick_id, matchup_id: $matchup_id, season_id: $season_id, week: $week, manager_id: $manager_id, predicted_winner_id: $predicted_winner_id, actual_winner_id: $actual_winner_id, is_correct: $is_correct)';
}


}

/// @nodoc
abstract mixin class $PickemResultCopyWith<$Res>  {
  factory $PickemResultCopyWith(PickemResult value, $Res Function(PickemResult) _then) = _$PickemResultCopyWithImpl;
@useResult
$Res call({
 String pick_id, String matchup_id, String season_id,@NumIntConverter() int week, String manager_id, String predicted_winner_id, String? actual_winner_id, bool? is_correct
});




}
/// @nodoc
class _$PickemResultCopyWithImpl<$Res>
    implements $PickemResultCopyWith<$Res> {
  _$PickemResultCopyWithImpl(this._self, this._then);

  final PickemResult _self;
  final $Res Function(PickemResult) _then;

/// Create a copy of PickemResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pick_id = null,Object? matchup_id = null,Object? season_id = null,Object? week = null,Object? manager_id = null,Object? predicted_winner_id = null,Object? actual_winner_id = freezed,Object? is_correct = freezed,}) {
  return _then(_self.copyWith(
pick_id: null == pick_id ? _self.pick_id : pick_id // ignore: cast_nullable_to_non_nullable
as String,matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,predicted_winner_id: null == predicted_winner_id ? _self.predicted_winner_id : predicted_winner_id // ignore: cast_nullable_to_non_nullable
as String,actual_winner_id: freezed == actual_winner_id ? _self.actual_winner_id : actual_winner_id // ignore: cast_nullable_to_non_nullable
as String?,is_correct: freezed == is_correct ? _self.is_correct : is_correct // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [PickemResult].
extension PickemResultPatterns on PickemResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PickemResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickemResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PickemResult value)  $default,){
final _that = this;
switch (_that) {
case _PickemResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PickemResult value)?  $default,){
final _that = this;
switch (_that) {
case _PickemResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pick_id,  String matchup_id,  String season_id, @NumIntConverter()  int week,  String manager_id,  String predicted_winner_id,  String? actual_winner_id,  bool? is_correct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickemResult() when $default != null:
return $default(_that.pick_id,_that.matchup_id,_that.season_id,_that.week,_that.manager_id,_that.predicted_winner_id,_that.actual_winner_id,_that.is_correct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pick_id,  String matchup_id,  String season_id, @NumIntConverter()  int week,  String manager_id,  String predicted_winner_id,  String? actual_winner_id,  bool? is_correct)  $default,) {final _that = this;
switch (_that) {
case _PickemResult():
return $default(_that.pick_id,_that.matchup_id,_that.season_id,_that.week,_that.manager_id,_that.predicted_winner_id,_that.actual_winner_id,_that.is_correct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pick_id,  String matchup_id,  String season_id, @NumIntConverter()  int week,  String manager_id,  String predicted_winner_id,  String? actual_winner_id,  bool? is_correct)?  $default,) {final _that = this;
switch (_that) {
case _PickemResult() when $default != null:
return $default(_that.pick_id,_that.matchup_id,_that.season_id,_that.week,_that.manager_id,_that.predicted_winner_id,_that.actual_winner_id,_that.is_correct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PickemResult implements PickemResult {
  const _PickemResult({required this.pick_id, required this.matchup_id, required this.season_id, @NumIntConverter() required this.week, required this.manager_id, required this.predicted_winner_id, this.actual_winner_id, this.is_correct});
  factory _PickemResult.fromJson(Map<String, dynamic> json) => _$PickemResultFromJson(json);

@override final  String pick_id;
@override final  String matchup_id;
@override final  String season_id;
@override@NumIntConverter() final  int week;
@override final  String manager_id;
@override final  String predicted_winner_id;
@override final  String? actual_winner_id;
@override final  bool? is_correct;

/// Create a copy of PickemResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickemResultCopyWith<_PickemResult> get copyWith => __$PickemResultCopyWithImpl<_PickemResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PickemResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickemResult&&(identical(other.pick_id, pick_id) || other.pick_id == pick_id)&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.predicted_winner_id, predicted_winner_id) || other.predicted_winner_id == predicted_winner_id)&&(identical(other.actual_winner_id, actual_winner_id) || other.actual_winner_id == actual_winner_id)&&(identical(other.is_correct, is_correct) || other.is_correct == is_correct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pick_id,matchup_id,season_id,week,manager_id,predicted_winner_id,actual_winner_id,is_correct);

@override
String toString() {
  return 'PickemResult(pick_id: $pick_id, matchup_id: $matchup_id, season_id: $season_id, week: $week, manager_id: $manager_id, predicted_winner_id: $predicted_winner_id, actual_winner_id: $actual_winner_id, is_correct: $is_correct)';
}


}

/// @nodoc
abstract mixin class _$PickemResultCopyWith<$Res> implements $PickemResultCopyWith<$Res> {
  factory _$PickemResultCopyWith(_PickemResult value, $Res Function(_PickemResult) _then) = __$PickemResultCopyWithImpl;
@override @useResult
$Res call({
 String pick_id, String matchup_id, String season_id,@NumIntConverter() int week, String manager_id, String predicted_winner_id, String? actual_winner_id, bool? is_correct
});




}
/// @nodoc
class __$PickemResultCopyWithImpl<$Res>
    implements _$PickemResultCopyWith<$Res> {
  __$PickemResultCopyWithImpl(this._self, this._then);

  final _PickemResult _self;
  final $Res Function(_PickemResult) _then;

/// Create a copy of PickemResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pick_id = null,Object? matchup_id = null,Object? season_id = null,Object? week = null,Object? manager_id = null,Object? predicted_winner_id = null,Object? actual_winner_id = freezed,Object? is_correct = freezed,}) {
  return _then(_PickemResult(
pick_id: null == pick_id ? _self.pick_id : pick_id // ignore: cast_nullable_to_non_nullable
as String,matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,predicted_winner_id: null == predicted_winner_id ? _self.predicted_winner_id : predicted_winner_id // ignore: cast_nullable_to_non_nullable
as String,actual_winner_id: freezed == actual_winner_id ? _self.actual_winner_id : actual_winner_id // ignore: cast_nullable_to_non_nullable
as String?,is_correct: freezed == is_correct ? _self.is_correct : is_correct // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on

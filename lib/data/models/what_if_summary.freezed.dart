// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'what_if_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WhatIfSummary {

 String get season_id; String get manager_id;@NumIntConverter() int get actual_wins;@NumIntConverter() int get actual_losses;@NumIntConverter() int get actual_ties;@NumIntConverter() int get best_case_wins;@NumIntConverter() int get worst_case_wins;@NumDoubleNullableConverter() double? get avg_wins_all_schedules;@NumDoubleNullableConverter() double? get wins_vs_average;
/// Create a copy of WhatIfSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhatIfSummaryCopyWith<WhatIfSummary> get copyWith => _$WhatIfSummaryCopyWithImpl<WhatIfSummary>(this as WhatIfSummary, _$identity);

  /// Serializes this WhatIfSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhatIfSummary&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.actual_wins, actual_wins) || other.actual_wins == actual_wins)&&(identical(other.actual_losses, actual_losses) || other.actual_losses == actual_losses)&&(identical(other.actual_ties, actual_ties) || other.actual_ties == actual_ties)&&(identical(other.best_case_wins, best_case_wins) || other.best_case_wins == best_case_wins)&&(identical(other.worst_case_wins, worst_case_wins) || other.worst_case_wins == worst_case_wins)&&(identical(other.avg_wins_all_schedules, avg_wins_all_schedules) || other.avg_wins_all_schedules == avg_wins_all_schedules)&&(identical(other.wins_vs_average, wins_vs_average) || other.wins_vs_average == wins_vs_average));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,actual_wins,actual_losses,actual_ties,best_case_wins,worst_case_wins,avg_wins_all_schedules,wins_vs_average);

@override
String toString() {
  return 'WhatIfSummary(season_id: $season_id, manager_id: $manager_id, actual_wins: $actual_wins, actual_losses: $actual_losses, actual_ties: $actual_ties, best_case_wins: $best_case_wins, worst_case_wins: $worst_case_wins, avg_wins_all_schedules: $avg_wins_all_schedules, wins_vs_average: $wins_vs_average)';
}


}

/// @nodoc
abstract mixin class $WhatIfSummaryCopyWith<$Res>  {
  factory $WhatIfSummaryCopyWith(WhatIfSummary value, $Res Function(WhatIfSummary) _then) = _$WhatIfSummaryCopyWithImpl;
@useResult
$Res call({
 String season_id, String manager_id,@NumIntConverter() int actual_wins,@NumIntConverter() int actual_losses,@NumIntConverter() int actual_ties,@NumIntConverter() int best_case_wins,@NumIntConverter() int worst_case_wins,@NumDoubleNullableConverter() double? avg_wins_all_schedules,@NumDoubleNullableConverter() double? wins_vs_average
});




}
/// @nodoc
class _$WhatIfSummaryCopyWithImpl<$Res>
    implements $WhatIfSummaryCopyWith<$Res> {
  _$WhatIfSummaryCopyWithImpl(this._self, this._then);

  final WhatIfSummary _self;
  final $Res Function(WhatIfSummary) _then;

/// Create a copy of WhatIfSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season_id = null,Object? manager_id = null,Object? actual_wins = null,Object? actual_losses = null,Object? actual_ties = null,Object? best_case_wins = null,Object? worst_case_wins = null,Object? avg_wins_all_schedules = freezed,Object? wins_vs_average = freezed,}) {
  return _then(_self.copyWith(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,actual_wins: null == actual_wins ? _self.actual_wins : actual_wins // ignore: cast_nullable_to_non_nullable
as int,actual_losses: null == actual_losses ? _self.actual_losses : actual_losses // ignore: cast_nullable_to_non_nullable
as int,actual_ties: null == actual_ties ? _self.actual_ties : actual_ties // ignore: cast_nullable_to_non_nullable
as int,best_case_wins: null == best_case_wins ? _self.best_case_wins : best_case_wins // ignore: cast_nullable_to_non_nullable
as int,worst_case_wins: null == worst_case_wins ? _self.worst_case_wins : worst_case_wins // ignore: cast_nullable_to_non_nullable
as int,avg_wins_all_schedules: freezed == avg_wins_all_schedules ? _self.avg_wins_all_schedules : avg_wins_all_schedules // ignore: cast_nullable_to_non_nullable
as double?,wins_vs_average: freezed == wins_vs_average ? _self.wins_vs_average : wins_vs_average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhatIfSummary].
extension WhatIfSummaryPatterns on WhatIfSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhatIfSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhatIfSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhatIfSummary value)  $default,){
final _that = this;
switch (_that) {
case _WhatIfSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhatIfSummary value)?  $default,){
final _that = this;
switch (_that) {
case _WhatIfSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season_id,  String manager_id, @NumIntConverter()  int actual_wins, @NumIntConverter()  int actual_losses, @NumIntConverter()  int actual_ties, @NumIntConverter()  int best_case_wins, @NumIntConverter()  int worst_case_wins, @NumDoubleNullableConverter()  double? avg_wins_all_schedules, @NumDoubleNullableConverter()  double? wins_vs_average)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhatIfSummary() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.actual_wins,_that.actual_losses,_that.actual_ties,_that.best_case_wins,_that.worst_case_wins,_that.avg_wins_all_schedules,_that.wins_vs_average);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season_id,  String manager_id, @NumIntConverter()  int actual_wins, @NumIntConverter()  int actual_losses, @NumIntConverter()  int actual_ties, @NumIntConverter()  int best_case_wins, @NumIntConverter()  int worst_case_wins, @NumDoubleNullableConverter()  double? avg_wins_all_schedules, @NumDoubleNullableConverter()  double? wins_vs_average)  $default,) {final _that = this;
switch (_that) {
case _WhatIfSummary():
return $default(_that.season_id,_that.manager_id,_that.actual_wins,_that.actual_losses,_that.actual_ties,_that.best_case_wins,_that.worst_case_wins,_that.avg_wins_all_schedules,_that.wins_vs_average);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season_id,  String manager_id, @NumIntConverter()  int actual_wins, @NumIntConverter()  int actual_losses, @NumIntConverter()  int actual_ties, @NumIntConverter()  int best_case_wins, @NumIntConverter()  int worst_case_wins, @NumDoubleNullableConverter()  double? avg_wins_all_schedules, @NumDoubleNullableConverter()  double? wins_vs_average)?  $default,) {final _that = this;
switch (_that) {
case _WhatIfSummary() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.actual_wins,_that.actual_losses,_that.actual_ties,_that.best_case_wins,_that.worst_case_wins,_that.avg_wins_all_schedules,_that.wins_vs_average);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WhatIfSummary implements WhatIfSummary {
  const _WhatIfSummary({required this.season_id, required this.manager_id, @NumIntConverter() required this.actual_wins, @NumIntConverter() required this.actual_losses, @NumIntConverter() required this.actual_ties, @NumIntConverter() required this.best_case_wins, @NumIntConverter() required this.worst_case_wins, @NumDoubleNullableConverter() this.avg_wins_all_schedules, @NumDoubleNullableConverter() this.wins_vs_average});
  factory _WhatIfSummary.fromJson(Map<String, dynamic> json) => _$WhatIfSummaryFromJson(json);

@override final  String season_id;
@override final  String manager_id;
@override@NumIntConverter() final  int actual_wins;
@override@NumIntConverter() final  int actual_losses;
@override@NumIntConverter() final  int actual_ties;
@override@NumIntConverter() final  int best_case_wins;
@override@NumIntConverter() final  int worst_case_wins;
@override@NumDoubleNullableConverter() final  double? avg_wins_all_schedules;
@override@NumDoubleNullableConverter() final  double? wins_vs_average;

/// Create a copy of WhatIfSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhatIfSummaryCopyWith<_WhatIfSummary> get copyWith => __$WhatIfSummaryCopyWithImpl<_WhatIfSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WhatIfSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhatIfSummary&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.actual_wins, actual_wins) || other.actual_wins == actual_wins)&&(identical(other.actual_losses, actual_losses) || other.actual_losses == actual_losses)&&(identical(other.actual_ties, actual_ties) || other.actual_ties == actual_ties)&&(identical(other.best_case_wins, best_case_wins) || other.best_case_wins == best_case_wins)&&(identical(other.worst_case_wins, worst_case_wins) || other.worst_case_wins == worst_case_wins)&&(identical(other.avg_wins_all_schedules, avg_wins_all_schedules) || other.avg_wins_all_schedules == avg_wins_all_schedules)&&(identical(other.wins_vs_average, wins_vs_average) || other.wins_vs_average == wins_vs_average));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,actual_wins,actual_losses,actual_ties,best_case_wins,worst_case_wins,avg_wins_all_schedules,wins_vs_average);

@override
String toString() {
  return 'WhatIfSummary(season_id: $season_id, manager_id: $manager_id, actual_wins: $actual_wins, actual_losses: $actual_losses, actual_ties: $actual_ties, best_case_wins: $best_case_wins, worst_case_wins: $worst_case_wins, avg_wins_all_schedules: $avg_wins_all_schedules, wins_vs_average: $wins_vs_average)';
}


}

/// @nodoc
abstract mixin class _$WhatIfSummaryCopyWith<$Res> implements $WhatIfSummaryCopyWith<$Res> {
  factory _$WhatIfSummaryCopyWith(_WhatIfSummary value, $Res Function(_WhatIfSummary) _then) = __$WhatIfSummaryCopyWithImpl;
@override @useResult
$Res call({
 String season_id, String manager_id,@NumIntConverter() int actual_wins,@NumIntConverter() int actual_losses,@NumIntConverter() int actual_ties,@NumIntConverter() int best_case_wins,@NumIntConverter() int worst_case_wins,@NumDoubleNullableConverter() double? avg_wins_all_schedules,@NumDoubleNullableConverter() double? wins_vs_average
});




}
/// @nodoc
class __$WhatIfSummaryCopyWithImpl<$Res>
    implements _$WhatIfSummaryCopyWith<$Res> {
  __$WhatIfSummaryCopyWithImpl(this._self, this._then);

  final _WhatIfSummary _self;
  final $Res Function(_WhatIfSummary) _then;

/// Create a copy of WhatIfSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season_id = null,Object? manager_id = null,Object? actual_wins = null,Object? actual_losses = null,Object? actual_ties = null,Object? best_case_wins = null,Object? worst_case_wins = null,Object? avg_wins_all_schedules = freezed,Object? wins_vs_average = freezed,}) {
  return _then(_WhatIfSummary(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,actual_wins: null == actual_wins ? _self.actual_wins : actual_wins // ignore: cast_nullable_to_non_nullable
as int,actual_losses: null == actual_losses ? _self.actual_losses : actual_losses // ignore: cast_nullable_to_non_nullable
as int,actual_ties: null == actual_ties ? _self.actual_ties : actual_ties // ignore: cast_nullable_to_non_nullable
as int,best_case_wins: null == best_case_wins ? _self.best_case_wins : best_case_wins // ignore: cast_nullable_to_non_nullable
as int,worst_case_wins: null == worst_case_wins ? _self.worst_case_wins : worst_case_wins // ignore: cast_nullable_to_non_nullable
as int,avg_wins_all_schedules: freezed == avg_wins_all_schedules ? _self.avg_wins_all_schedules : avg_wins_all_schedules // ignore: cast_nullable_to_non_nullable
as double?,wins_vs_average: freezed == wins_vs_average ? _self.wins_vs_average : wins_vs_average // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

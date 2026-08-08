// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'what_if_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WhatIfSchedule {

 String get season_id; String get manager_id; String get schedule_of;@NumIntConverter() int get games;@NumIntConverter() int get wins;@NumIntConverter() int get losses;@NumIntConverter() int get ties;@NumDoubleNullableConverter() double? get win_pct;
/// Create a copy of WhatIfSchedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhatIfScheduleCopyWith<WhatIfSchedule> get copyWith => _$WhatIfScheduleCopyWithImpl<WhatIfSchedule>(this as WhatIfSchedule, _$identity);

  /// Serializes this WhatIfSchedule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhatIfSchedule&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.schedule_of, schedule_of) || other.schedule_of == schedule_of)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,schedule_of,games,wins,losses,ties,win_pct);

@override
String toString() {
  return 'WhatIfSchedule(season_id: $season_id, manager_id: $manager_id, schedule_of: $schedule_of, games: $games, wins: $wins, losses: $losses, ties: $ties, win_pct: $win_pct)';
}


}

/// @nodoc
abstract mixin class $WhatIfScheduleCopyWith<$Res>  {
  factory $WhatIfScheduleCopyWith(WhatIfSchedule value, $Res Function(WhatIfSchedule) _then) = _$WhatIfScheduleCopyWithImpl;
@useResult
$Res call({
 String season_id, String manager_id, String schedule_of,@NumIntConverter() int games,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumDoubleNullableConverter() double? win_pct
});




}
/// @nodoc
class _$WhatIfScheduleCopyWithImpl<$Res>
    implements $WhatIfScheduleCopyWith<$Res> {
  _$WhatIfScheduleCopyWithImpl(this._self, this._then);

  final WhatIfSchedule _self;
  final $Res Function(WhatIfSchedule) _then;

/// Create a copy of WhatIfSchedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? season_id = null,Object? manager_id = null,Object? schedule_of = null,Object? games = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? win_pct = freezed,}) {
  return _then(_self.copyWith(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,schedule_of: null == schedule_of ? _self.schedule_of : schedule_of // ignore: cast_nullable_to_non_nullable
as String,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhatIfSchedule].
extension WhatIfSchedulePatterns on WhatIfSchedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhatIfSchedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhatIfSchedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhatIfSchedule value)  $default,){
final _that = this;
switch (_that) {
case _WhatIfSchedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhatIfSchedule value)?  $default,){
final _that = this;
switch (_that) {
case _WhatIfSchedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String season_id,  String manager_id,  String schedule_of, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? win_pct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhatIfSchedule() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.schedule_of,_that.games,_that.wins,_that.losses,_that.ties,_that.win_pct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String season_id,  String manager_id,  String schedule_of, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? win_pct)  $default,) {final _that = this;
switch (_that) {
case _WhatIfSchedule():
return $default(_that.season_id,_that.manager_id,_that.schedule_of,_that.games,_that.wins,_that.losses,_that.ties,_that.win_pct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String season_id,  String manager_id,  String schedule_of, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? win_pct)?  $default,) {final _that = this;
switch (_that) {
case _WhatIfSchedule() when $default != null:
return $default(_that.season_id,_that.manager_id,_that.schedule_of,_that.games,_that.wins,_that.losses,_that.ties,_that.win_pct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WhatIfSchedule implements WhatIfSchedule {
  const _WhatIfSchedule({required this.season_id, required this.manager_id, required this.schedule_of, @NumIntConverter() required this.games, @NumIntConverter() required this.wins, @NumIntConverter() required this.losses, @NumIntConverter() required this.ties, @NumDoubleNullableConverter() this.win_pct});
  factory _WhatIfSchedule.fromJson(Map<String, dynamic> json) => _$WhatIfScheduleFromJson(json);

@override final  String season_id;
@override final  String manager_id;
@override final  String schedule_of;
@override@NumIntConverter() final  int games;
@override@NumIntConverter() final  int wins;
@override@NumIntConverter() final  int losses;
@override@NumIntConverter() final  int ties;
@override@NumDoubleNullableConverter() final  double? win_pct;

/// Create a copy of WhatIfSchedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhatIfScheduleCopyWith<_WhatIfSchedule> get copyWith => __$WhatIfScheduleCopyWithImpl<_WhatIfSchedule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WhatIfScheduleToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhatIfSchedule&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.schedule_of, schedule_of) || other.schedule_of == schedule_of)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,season_id,manager_id,schedule_of,games,wins,losses,ties,win_pct);

@override
String toString() {
  return 'WhatIfSchedule(season_id: $season_id, manager_id: $manager_id, schedule_of: $schedule_of, games: $games, wins: $wins, losses: $losses, ties: $ties, win_pct: $win_pct)';
}


}

/// @nodoc
abstract mixin class _$WhatIfScheduleCopyWith<$Res> implements $WhatIfScheduleCopyWith<$Res> {
  factory _$WhatIfScheduleCopyWith(_WhatIfSchedule value, $Res Function(_WhatIfSchedule) _then) = __$WhatIfScheduleCopyWithImpl;
@override @useResult
$Res call({
 String season_id, String manager_id, String schedule_of,@NumIntConverter() int games,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumDoubleNullableConverter() double? win_pct
});




}
/// @nodoc
class __$WhatIfScheduleCopyWithImpl<$Res>
    implements _$WhatIfScheduleCopyWith<$Res> {
  __$WhatIfScheduleCopyWithImpl(this._self, this._then);

  final _WhatIfSchedule _self;
  final $Res Function(_WhatIfSchedule) _then;

/// Create a copy of WhatIfSchedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? season_id = null,Object? manager_id = null,Object? schedule_of = null,Object? games = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? win_pct = freezed,}) {
  return _then(_WhatIfSchedule(
season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,schedule_of: null == schedule_of ? _self.schedule_of : schedule_of // ignore: cast_nullable_to_non_nullable
as String,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

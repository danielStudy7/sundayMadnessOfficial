// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_matchup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OpenMatchup {

 String get matchup_id; String get season_id; String get league_id;@NumIntConverter() int get year;@NumIntConverter() int get week; String get home_manager_id; String get home_name; String get away_manager_id; String get away_name; bool get has_picked; String? get my_pick;
/// Create a copy of OpenMatchup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenMatchupCopyWith<OpenMatchup> get copyWith => _$OpenMatchupCopyWithImpl<OpenMatchup>(this as OpenMatchup, _$identity);

  /// Serializes this OpenMatchup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenMatchup&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.week, week) || other.week == week)&&(identical(other.home_manager_id, home_manager_id) || other.home_manager_id == home_manager_id)&&(identical(other.home_name, home_name) || other.home_name == home_name)&&(identical(other.away_manager_id, away_manager_id) || other.away_manager_id == away_manager_id)&&(identical(other.away_name, away_name) || other.away_name == away_name)&&(identical(other.has_picked, has_picked) || other.has_picked == has_picked)&&(identical(other.my_pick, my_pick) || other.my_pick == my_pick));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchup_id,season_id,league_id,year,week,home_manager_id,home_name,away_manager_id,away_name,has_picked,my_pick);

@override
String toString() {
  return 'OpenMatchup(matchup_id: $matchup_id, season_id: $season_id, league_id: $league_id, year: $year, week: $week, home_manager_id: $home_manager_id, home_name: $home_name, away_manager_id: $away_manager_id, away_name: $away_name, has_picked: $has_picked, my_pick: $my_pick)';
}


}

/// @nodoc
abstract mixin class $OpenMatchupCopyWith<$Res>  {
  factory $OpenMatchupCopyWith(OpenMatchup value, $Res Function(OpenMatchup) _then) = _$OpenMatchupCopyWithImpl;
@useResult
$Res call({
 String matchup_id, String season_id, String league_id,@NumIntConverter() int year,@NumIntConverter() int week, String home_manager_id, String home_name, String away_manager_id, String away_name, bool has_picked, String? my_pick
});




}
/// @nodoc
class _$OpenMatchupCopyWithImpl<$Res>
    implements $OpenMatchupCopyWith<$Res> {
  _$OpenMatchupCopyWithImpl(this._self, this._then);

  final OpenMatchup _self;
  final $Res Function(OpenMatchup) _then;

/// Create a copy of OpenMatchup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchup_id = null,Object? season_id = null,Object? league_id = null,Object? year = null,Object? week = null,Object? home_manager_id = null,Object? home_name = null,Object? away_manager_id = null,Object? away_name = null,Object? has_picked = null,Object? my_pick = freezed,}) {
  return _then(_self.copyWith(
matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,home_manager_id: null == home_manager_id ? _self.home_manager_id : home_manager_id // ignore: cast_nullable_to_non_nullable
as String,home_name: null == home_name ? _self.home_name : home_name // ignore: cast_nullable_to_non_nullable
as String,away_manager_id: null == away_manager_id ? _self.away_manager_id : away_manager_id // ignore: cast_nullable_to_non_nullable
as String,away_name: null == away_name ? _self.away_name : away_name // ignore: cast_nullable_to_non_nullable
as String,has_picked: null == has_picked ? _self.has_picked : has_picked // ignore: cast_nullable_to_non_nullable
as bool,my_pick: freezed == my_pick ? _self.my_pick : my_pick // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenMatchup].
extension OpenMatchupPatterns on OpenMatchup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenMatchup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenMatchup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenMatchup value)  $default,){
final _that = this;
switch (_that) {
case _OpenMatchup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenMatchup value)?  $default,){
final _that = this;
switch (_that) {
case _OpenMatchup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String matchup_id,  String season_id,  String league_id, @NumIntConverter()  int year, @NumIntConverter()  int week,  String home_manager_id,  String home_name,  String away_manager_id,  String away_name,  bool has_picked,  String? my_pick)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenMatchup() when $default != null:
return $default(_that.matchup_id,_that.season_id,_that.league_id,_that.year,_that.week,_that.home_manager_id,_that.home_name,_that.away_manager_id,_that.away_name,_that.has_picked,_that.my_pick);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String matchup_id,  String season_id,  String league_id, @NumIntConverter()  int year, @NumIntConverter()  int week,  String home_manager_id,  String home_name,  String away_manager_id,  String away_name,  bool has_picked,  String? my_pick)  $default,) {final _that = this;
switch (_that) {
case _OpenMatchup():
return $default(_that.matchup_id,_that.season_id,_that.league_id,_that.year,_that.week,_that.home_manager_id,_that.home_name,_that.away_manager_id,_that.away_name,_that.has_picked,_that.my_pick);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String matchup_id,  String season_id,  String league_id, @NumIntConverter()  int year, @NumIntConverter()  int week,  String home_manager_id,  String home_name,  String away_manager_id,  String away_name,  bool has_picked,  String? my_pick)?  $default,) {final _that = this;
switch (_that) {
case _OpenMatchup() when $default != null:
return $default(_that.matchup_id,_that.season_id,_that.league_id,_that.year,_that.week,_that.home_manager_id,_that.home_name,_that.away_manager_id,_that.away_name,_that.has_picked,_that.my_pick);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenMatchup implements OpenMatchup {
  const _OpenMatchup({required this.matchup_id, required this.season_id, required this.league_id, @NumIntConverter() required this.year, @NumIntConverter() required this.week, required this.home_manager_id, required this.home_name, required this.away_manager_id, required this.away_name, this.has_picked = false, this.my_pick});
  factory _OpenMatchup.fromJson(Map<String, dynamic> json) => _$OpenMatchupFromJson(json);

@override final  String matchup_id;
@override final  String season_id;
@override final  String league_id;
@override@NumIntConverter() final  int year;
@override@NumIntConverter() final  int week;
@override final  String home_manager_id;
@override final  String home_name;
@override final  String away_manager_id;
@override final  String away_name;
@override@JsonKey() final  bool has_picked;
@override final  String? my_pick;

/// Create a copy of OpenMatchup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenMatchupCopyWith<_OpenMatchup> get copyWith => __$OpenMatchupCopyWithImpl<_OpenMatchup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenMatchupToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenMatchup&&(identical(other.matchup_id, matchup_id) || other.matchup_id == matchup_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.week, week) || other.week == week)&&(identical(other.home_manager_id, home_manager_id) || other.home_manager_id == home_manager_id)&&(identical(other.home_name, home_name) || other.home_name == home_name)&&(identical(other.away_manager_id, away_manager_id) || other.away_manager_id == away_manager_id)&&(identical(other.away_name, away_name) || other.away_name == away_name)&&(identical(other.has_picked, has_picked) || other.has_picked == has_picked)&&(identical(other.my_pick, my_pick) || other.my_pick == my_pick));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchup_id,season_id,league_id,year,week,home_manager_id,home_name,away_manager_id,away_name,has_picked,my_pick);

@override
String toString() {
  return 'OpenMatchup(matchup_id: $matchup_id, season_id: $season_id, league_id: $league_id, year: $year, week: $week, home_manager_id: $home_manager_id, home_name: $home_name, away_manager_id: $away_manager_id, away_name: $away_name, has_picked: $has_picked, my_pick: $my_pick)';
}


}

/// @nodoc
abstract mixin class _$OpenMatchupCopyWith<$Res> implements $OpenMatchupCopyWith<$Res> {
  factory _$OpenMatchupCopyWith(_OpenMatchup value, $Res Function(_OpenMatchup) _then) = __$OpenMatchupCopyWithImpl;
@override @useResult
$Res call({
 String matchup_id, String season_id, String league_id,@NumIntConverter() int year,@NumIntConverter() int week, String home_manager_id, String home_name, String away_manager_id, String away_name, bool has_picked, String? my_pick
});




}
/// @nodoc
class __$OpenMatchupCopyWithImpl<$Res>
    implements _$OpenMatchupCopyWith<$Res> {
  __$OpenMatchupCopyWithImpl(this._self, this._then);

  final _OpenMatchup _self;
  final $Res Function(_OpenMatchup) _then;

/// Create a copy of OpenMatchup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchup_id = null,Object? season_id = null,Object? league_id = null,Object? year = null,Object? week = null,Object? home_manager_id = null,Object? home_name = null,Object? away_manager_id = null,Object? away_name = null,Object? has_picked = null,Object? my_pick = freezed,}) {
  return _then(_OpenMatchup(
matchup_id: null == matchup_id ? _self.matchup_id : matchup_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,home_manager_id: null == home_manager_id ? _self.home_manager_id : home_manager_id // ignore: cast_nullable_to_non_nullable
as String,home_name: null == home_name ? _self.home_name : home_name // ignore: cast_nullable_to_non_nullable
as String,away_manager_id: null == away_manager_id ? _self.away_manager_id : away_manager_id // ignore: cast_nullable_to_non_nullable
as String,away_name: null == away_name ? _self.away_name : away_name // ignore: cast_nullable_to_non_nullable
as String,has_picked: null == has_picked ? _self.has_picked : has_picked // ignore: cast_nullable_to_non_nullable
as bool,my_pick: freezed == my_pick ? _self.my_pick : my_pick // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

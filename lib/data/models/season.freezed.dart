// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'season.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Season {

 String get id; String get league_id;@NumIntConverter() int get year;@NumIntNullableConverter() int? get regular_season_games;@NumIntNullableConverter() int? get num_teams; bool get is_complete; String? get champion_id; String? get runner_up_id; String? get toilet_bowl_id; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of Season
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonCopyWith<Season> get copyWith => _$SeasonCopyWithImpl<Season>(this as Season, _$identity);

  /// Serializes this Season to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Season&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.regular_season_games, regular_season_games) || other.regular_season_games == regular_season_games)&&(identical(other.num_teams, num_teams) || other.num_teams == num_teams)&&(identical(other.is_complete, is_complete) || other.is_complete == is_complete)&&(identical(other.champion_id, champion_id) || other.champion_id == champion_id)&&(identical(other.runner_up_id, runner_up_id) || other.runner_up_id == runner_up_id)&&(identical(other.toilet_bowl_id, toilet_bowl_id) || other.toilet_bowl_id == toilet_bowl_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,year,regular_season_games,num_teams,is_complete,champion_id,runner_up_id,toilet_bowl_id,created_at,updated_at);

@override
String toString() {
  return 'Season(id: $id, league_id: $league_id, year: $year, regular_season_games: $regular_season_games, num_teams: $num_teams, is_complete: $is_complete, champion_id: $champion_id, runner_up_id: $runner_up_id, toilet_bowl_id: $toilet_bowl_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $SeasonCopyWith<$Res>  {
  factory $SeasonCopyWith(Season value, $Res Function(Season) _then) = _$SeasonCopyWithImpl;
@useResult
$Res call({
 String id, String league_id,@NumIntConverter() int year,@NumIntNullableConverter() int? regular_season_games,@NumIntNullableConverter() int? num_teams, bool is_complete, String? champion_id, String? runner_up_id, String? toilet_bowl_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$SeasonCopyWithImpl<$Res>
    implements $SeasonCopyWith<$Res> {
  _$SeasonCopyWithImpl(this._self, this._then);

  final Season _self;
  final $Res Function(Season) _then;

/// Create a copy of Season
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? league_id = null,Object? year = null,Object? regular_season_games = freezed,Object? num_teams = freezed,Object? is_complete = null,Object? champion_id = freezed,Object? runner_up_id = freezed,Object? toilet_bowl_id = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,regular_season_games: freezed == regular_season_games ? _self.regular_season_games : regular_season_games // ignore: cast_nullable_to_non_nullable
as int?,num_teams: freezed == num_teams ? _self.num_teams : num_teams // ignore: cast_nullable_to_non_nullable
as int?,is_complete: null == is_complete ? _self.is_complete : is_complete // ignore: cast_nullable_to_non_nullable
as bool,champion_id: freezed == champion_id ? _self.champion_id : champion_id // ignore: cast_nullable_to_non_nullable
as String?,runner_up_id: freezed == runner_up_id ? _self.runner_up_id : runner_up_id // ignore: cast_nullable_to_non_nullable
as String?,toilet_bowl_id: freezed == toilet_bowl_id ? _self.toilet_bowl_id : toilet_bowl_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Season].
extension SeasonPatterns on Season {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Season value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Season() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Season value)  $default,){
final _that = this;
switch (_that) {
case _Season():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Season value)?  $default,){
final _that = this;
switch (_that) {
case _Season() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String league_id, @NumIntConverter()  int year, @NumIntNullableConverter()  int? regular_season_games, @NumIntNullableConverter()  int? num_teams,  bool is_complete,  String? champion_id,  String? runner_up_id,  String? toilet_bowl_id,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Season() when $default != null:
return $default(_that.id,_that.league_id,_that.year,_that.regular_season_games,_that.num_teams,_that.is_complete,_that.champion_id,_that.runner_up_id,_that.toilet_bowl_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String league_id, @NumIntConverter()  int year, @NumIntNullableConverter()  int? regular_season_games, @NumIntNullableConverter()  int? num_teams,  bool is_complete,  String? champion_id,  String? runner_up_id,  String? toilet_bowl_id,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _Season():
return $default(_that.id,_that.league_id,_that.year,_that.regular_season_games,_that.num_teams,_that.is_complete,_that.champion_id,_that.runner_up_id,_that.toilet_bowl_id,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String league_id, @NumIntConverter()  int year, @NumIntNullableConverter()  int? regular_season_games, @NumIntNullableConverter()  int? num_teams,  bool is_complete,  String? champion_id,  String? runner_up_id,  String? toilet_bowl_id,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _Season() when $default != null:
return $default(_that.id,_that.league_id,_that.year,_that.regular_season_games,_that.num_teams,_that.is_complete,_that.champion_id,_that.runner_up_id,_that.toilet_bowl_id,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Season implements Season {
  const _Season({required this.id, required this.league_id, @NumIntConverter() required this.year, @NumIntNullableConverter() this.regular_season_games, @NumIntNullableConverter() this.num_teams, this.is_complete = false, this.champion_id, this.runner_up_id, this.toilet_bowl_id, this.created_at, this.updated_at});
  factory _Season.fromJson(Map<String, dynamic> json) => _$SeasonFromJson(json);

@override final  String id;
@override final  String league_id;
@override@NumIntConverter() final  int year;
@override@NumIntNullableConverter() final  int? regular_season_games;
@override@NumIntNullableConverter() final  int? num_teams;
@override@JsonKey() final  bool is_complete;
@override final  String? champion_id;
@override final  String? runner_up_id;
@override final  String? toilet_bowl_id;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of Season
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonCopyWith<_Season> get copyWith => __$SeasonCopyWithImpl<_Season>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeasonToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Season&&(identical(other.id, id) || other.id == id)&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.regular_season_games, regular_season_games) || other.regular_season_games == regular_season_games)&&(identical(other.num_teams, num_teams) || other.num_teams == num_teams)&&(identical(other.is_complete, is_complete) || other.is_complete == is_complete)&&(identical(other.champion_id, champion_id) || other.champion_id == champion_id)&&(identical(other.runner_up_id, runner_up_id) || other.runner_up_id == runner_up_id)&&(identical(other.toilet_bowl_id, toilet_bowl_id) || other.toilet_bowl_id == toilet_bowl_id)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,league_id,year,regular_season_games,num_teams,is_complete,champion_id,runner_up_id,toilet_bowl_id,created_at,updated_at);

@override
String toString() {
  return 'Season(id: $id, league_id: $league_id, year: $year, regular_season_games: $regular_season_games, num_teams: $num_teams, is_complete: $is_complete, champion_id: $champion_id, runner_up_id: $runner_up_id, toilet_bowl_id: $toilet_bowl_id, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$SeasonCopyWith<$Res> implements $SeasonCopyWith<$Res> {
  factory _$SeasonCopyWith(_Season value, $Res Function(_Season) _then) = __$SeasonCopyWithImpl;
@override @useResult
$Res call({
 String id, String league_id,@NumIntConverter() int year,@NumIntNullableConverter() int? regular_season_games,@NumIntNullableConverter() int? num_teams, bool is_complete, String? champion_id, String? runner_up_id, String? toilet_bowl_id, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$SeasonCopyWithImpl<$Res>
    implements _$SeasonCopyWith<$Res> {
  __$SeasonCopyWithImpl(this._self, this._then);

  final _Season _self;
  final $Res Function(_Season) _then;

/// Create a copy of Season
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? league_id = null,Object? year = null,Object? regular_season_games = freezed,Object? num_teams = freezed,Object? is_complete = null,Object? champion_id = freezed,Object? runner_up_id = freezed,Object? toilet_bowl_id = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_Season(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,regular_season_games: freezed == regular_season_games ? _self.regular_season_games : regular_season_games // ignore: cast_nullable_to_non_nullable
as int?,num_teams: freezed == num_teams ? _self.num_teams : num_teams // ignore: cast_nullable_to_non_nullable
as int?,is_complete: null == is_complete ? _self.is_complete : is_complete // ignore: cast_nullable_to_non_nullable
as bool,champion_id: freezed == champion_id ? _self.champion_id : champion_id // ignore: cast_nullable_to_non_nullable
as String?,runner_up_id: freezed == runner_up_id ? _self.runner_up_id : runner_up_id // ignore: cast_nullable_to_non_nullable
as String?,toilet_bowl_id: freezed == toilet_bowl_id ? _self.toilet_bowl_id : toilet_bowl_id // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

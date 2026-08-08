// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matchup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Matchup {

 String get id; String get season_id;@NumIntConverter() int get week; bool get is_playoff; bool get is_consolation; bool get is_final; String get home_manager_id; String get away_manager_id;@NumDoubleConverter() double get home_points;@NumDoubleConverter() double get away_points; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of Matchup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchupCopyWith<Matchup> get copyWith => _$MatchupCopyWithImpl<Matchup>(this as Matchup, _$identity);

  /// Serializes this Matchup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Matchup&&(identical(other.id, id) || other.id == id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.is_playoff, is_playoff) || other.is_playoff == is_playoff)&&(identical(other.is_consolation, is_consolation) || other.is_consolation == is_consolation)&&(identical(other.is_final, is_final) || other.is_final == is_final)&&(identical(other.home_manager_id, home_manager_id) || other.home_manager_id == home_manager_id)&&(identical(other.away_manager_id, away_manager_id) || other.away_manager_id == away_manager_id)&&(identical(other.home_points, home_points) || other.home_points == home_points)&&(identical(other.away_points, away_points) || other.away_points == away_points)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,season_id,week,is_playoff,is_consolation,is_final,home_manager_id,away_manager_id,home_points,away_points,created_at,updated_at);

@override
String toString() {
  return 'Matchup(id: $id, season_id: $season_id, week: $week, is_playoff: $is_playoff, is_consolation: $is_consolation, is_final: $is_final, home_manager_id: $home_manager_id, away_manager_id: $away_manager_id, home_points: $home_points, away_points: $away_points, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $MatchupCopyWith<$Res>  {
  factory $MatchupCopyWith(Matchup value, $Res Function(Matchup) _then) = _$MatchupCopyWithImpl;
@useResult
$Res call({
 String id, String season_id,@NumIntConverter() int week, bool is_playoff, bool is_consolation, bool is_final, String home_manager_id, String away_manager_id,@NumDoubleConverter() double home_points,@NumDoubleConverter() double away_points, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$MatchupCopyWithImpl<$Res>
    implements $MatchupCopyWith<$Res> {
  _$MatchupCopyWithImpl(this._self, this._then);

  final Matchup _self;
  final $Res Function(Matchup) _then;

/// Create a copy of Matchup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? season_id = null,Object? week = null,Object? is_playoff = null,Object? is_consolation = null,Object? is_final = null,Object? home_manager_id = null,Object? away_manager_id = null,Object? home_points = null,Object? away_points = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,is_playoff: null == is_playoff ? _self.is_playoff : is_playoff // ignore: cast_nullable_to_non_nullable
as bool,is_consolation: null == is_consolation ? _self.is_consolation : is_consolation // ignore: cast_nullable_to_non_nullable
as bool,is_final: null == is_final ? _self.is_final : is_final // ignore: cast_nullable_to_non_nullable
as bool,home_manager_id: null == home_manager_id ? _self.home_manager_id : home_manager_id // ignore: cast_nullable_to_non_nullable
as String,away_manager_id: null == away_manager_id ? _self.away_manager_id : away_manager_id // ignore: cast_nullable_to_non_nullable
as String,home_points: null == home_points ? _self.home_points : home_points // ignore: cast_nullable_to_non_nullable
as double,away_points: null == away_points ? _self.away_points : away_points // ignore: cast_nullable_to_non_nullable
as double,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Matchup].
extension MatchupPatterns on Matchup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Matchup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Matchup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Matchup value)  $default,){
final _that = this;
switch (_that) {
case _Matchup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Matchup value)?  $default,){
final _that = this;
switch (_that) {
case _Matchup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String season_id, @NumIntConverter()  int week,  bool is_playoff,  bool is_consolation,  bool is_final,  String home_manager_id,  String away_manager_id, @NumDoubleConverter()  double home_points, @NumDoubleConverter()  double away_points,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Matchup() when $default != null:
return $default(_that.id,_that.season_id,_that.week,_that.is_playoff,_that.is_consolation,_that.is_final,_that.home_manager_id,_that.away_manager_id,_that.home_points,_that.away_points,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String season_id, @NumIntConverter()  int week,  bool is_playoff,  bool is_consolation,  bool is_final,  String home_manager_id,  String away_manager_id, @NumDoubleConverter()  double home_points, @NumDoubleConverter()  double away_points,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _Matchup():
return $default(_that.id,_that.season_id,_that.week,_that.is_playoff,_that.is_consolation,_that.is_final,_that.home_manager_id,_that.away_manager_id,_that.home_points,_that.away_points,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String season_id, @NumIntConverter()  int week,  bool is_playoff,  bool is_consolation,  bool is_final,  String home_manager_id,  String away_manager_id, @NumDoubleConverter()  double home_points, @NumDoubleConverter()  double away_points,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _Matchup() when $default != null:
return $default(_that.id,_that.season_id,_that.week,_that.is_playoff,_that.is_consolation,_that.is_final,_that.home_manager_id,_that.away_manager_id,_that.home_points,_that.away_points,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Matchup implements Matchup {
  const _Matchup({required this.id, required this.season_id, @NumIntConverter() required this.week, this.is_playoff = false, this.is_consolation = false, this.is_final = true, required this.home_manager_id, required this.away_manager_id, @NumDoubleConverter() required this.home_points, @NumDoubleConverter() required this.away_points, this.created_at, this.updated_at});
  factory _Matchup.fromJson(Map<String, dynamic> json) => _$MatchupFromJson(json);

@override final  String id;
@override final  String season_id;
@override@NumIntConverter() final  int week;
@override@JsonKey() final  bool is_playoff;
@override@JsonKey() final  bool is_consolation;
@override@JsonKey() final  bool is_final;
@override final  String home_manager_id;
@override final  String away_manager_id;
@override@NumDoubleConverter() final  double home_points;
@override@NumDoubleConverter() final  double away_points;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of Matchup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchupCopyWith<_Matchup> get copyWith => __$MatchupCopyWithImpl<_Matchup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchupToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Matchup&&(identical(other.id, id) || other.id == id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.is_playoff, is_playoff) || other.is_playoff == is_playoff)&&(identical(other.is_consolation, is_consolation) || other.is_consolation == is_consolation)&&(identical(other.is_final, is_final) || other.is_final == is_final)&&(identical(other.home_manager_id, home_manager_id) || other.home_manager_id == home_manager_id)&&(identical(other.away_manager_id, away_manager_id) || other.away_manager_id == away_manager_id)&&(identical(other.home_points, home_points) || other.home_points == home_points)&&(identical(other.away_points, away_points) || other.away_points == away_points)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,season_id,week,is_playoff,is_consolation,is_final,home_manager_id,away_manager_id,home_points,away_points,created_at,updated_at);

@override
String toString() {
  return 'Matchup(id: $id, season_id: $season_id, week: $week, is_playoff: $is_playoff, is_consolation: $is_consolation, is_final: $is_final, home_manager_id: $home_manager_id, away_manager_id: $away_manager_id, home_points: $home_points, away_points: $away_points, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$MatchupCopyWith<$Res> implements $MatchupCopyWith<$Res> {
  factory _$MatchupCopyWith(_Matchup value, $Res Function(_Matchup) _then) = __$MatchupCopyWithImpl;
@override @useResult
$Res call({
 String id, String season_id,@NumIntConverter() int week, bool is_playoff, bool is_consolation, bool is_final, String home_manager_id, String away_manager_id,@NumDoubleConverter() double home_points,@NumDoubleConverter() double away_points, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$MatchupCopyWithImpl<$Res>
    implements _$MatchupCopyWith<$Res> {
  __$MatchupCopyWithImpl(this._self, this._then);

  final _Matchup _self;
  final $Res Function(_Matchup) _then;

/// Create a copy of Matchup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? season_id = null,Object? week = null,Object? is_playoff = null,Object? is_consolation = null,Object? is_final = null,Object? home_manager_id = null,Object? away_manager_id = null,Object? home_points = null,Object? away_points = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_Matchup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int,is_playoff: null == is_playoff ? _self.is_playoff : is_playoff // ignore: cast_nullable_to_non_nullable
as bool,is_consolation: null == is_consolation ? _self.is_consolation : is_consolation // ignore: cast_nullable_to_non_nullable
as bool,is_final: null == is_final ? _self.is_final : is_final // ignore: cast_nullable_to_non_nullable
as bool,home_manager_id: null == home_manager_id ? _self.home_manager_id : home_manager_id // ignore: cast_nullable_to_non_nullable
as String,away_manager_id: null == away_manager_id ? _self.away_manager_id : away_manager_id // ignore: cast_nullable_to_non_nullable
as String,home_points: null == home_points ? _self.home_points : home_points // ignore: cast_nullable_to_non_nullable
as double,away_points: null == away_points ? _self.away_points : away_points // ignore: cast_nullable_to_non_nullable
as double,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

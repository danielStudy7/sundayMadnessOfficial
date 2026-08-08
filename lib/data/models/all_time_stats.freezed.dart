// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'all_time_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AllTimeStats {

 String get manager_id; String get display_name;@NumIntConverter() int get seasons;@NumDoubleConverter() double get total_pf;@NumDoubleConverter() double get total_pa;@NumIntConverter() int get wins;@NumIntConverter() int get losses;@NumIntConverter() int get ties;@NumIntConverter() int get games;@NumDoubleNullableConverter() double? get ppg;@NumDoubleNullableConverter() double? get papg;@NumDoubleNullableConverter() double? get win_pct;@NumIntConverter() int get playoff_appearances;
/// Create a copy of AllTimeStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllTimeStatsCopyWith<AllTimeStats> get copyWith => _$AllTimeStatsCopyWithImpl<AllTimeStats>(this as AllTimeStats, _$identity);

  /// Serializes this AllTimeStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AllTimeStats&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.seasons, seasons) || other.seasons == seasons)&&(identical(other.total_pf, total_pf) || other.total_pf == total_pf)&&(identical(other.total_pa, total_pa) || other.total_pa == total_pa)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.games, games) || other.games == games)&&(identical(other.ppg, ppg) || other.ppg == ppg)&&(identical(other.papg, papg) || other.papg == papg)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct)&&(identical(other.playoff_appearances, playoff_appearances) || other.playoff_appearances == playoff_appearances));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,seasons,total_pf,total_pa,wins,losses,ties,games,ppg,papg,win_pct,playoff_appearances);

@override
String toString() {
  return 'AllTimeStats(manager_id: $manager_id, display_name: $display_name, seasons: $seasons, total_pf: $total_pf, total_pa: $total_pa, wins: $wins, losses: $losses, ties: $ties, games: $games, ppg: $ppg, papg: $papg, win_pct: $win_pct, playoff_appearances: $playoff_appearances)';
}


}

/// @nodoc
abstract mixin class $AllTimeStatsCopyWith<$Res>  {
  factory $AllTimeStatsCopyWith(AllTimeStats value, $Res Function(AllTimeStats) _then) = _$AllTimeStatsCopyWithImpl;
@useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int seasons,@NumDoubleConverter() double total_pf,@NumDoubleConverter() double total_pa,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumIntConverter() int games,@NumDoubleNullableConverter() double? ppg,@NumDoubleNullableConverter() double? papg,@NumDoubleNullableConverter() double? win_pct,@NumIntConverter() int playoff_appearances
});




}
/// @nodoc
class _$AllTimeStatsCopyWithImpl<$Res>
    implements $AllTimeStatsCopyWith<$Res> {
  _$AllTimeStatsCopyWithImpl(this._self, this._then);

  final AllTimeStats _self;
  final $Res Function(AllTimeStats) _then;

/// Create a copy of AllTimeStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? display_name = null,Object? seasons = null,Object? total_pf = null,Object? total_pa = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? games = null,Object? ppg = freezed,Object? papg = freezed,Object? win_pct = freezed,Object? playoff_appearances = null,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as int,total_pf: null == total_pf ? _self.total_pf : total_pf // ignore: cast_nullable_to_non_nullable
as double,total_pa: null == total_pa ? _self.total_pa : total_pa // ignore: cast_nullable_to_non_nullable
as double,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,ppg: freezed == ppg ? _self.ppg : ppg // ignore: cast_nullable_to_non_nullable
as double?,papg: freezed == papg ? _self.papg : papg // ignore: cast_nullable_to_non_nullable
as double?,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,playoff_appearances: null == playoff_appearances ? _self.playoff_appearances : playoff_appearances // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AllTimeStats].
extension AllTimeStatsPatterns on AllTimeStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AllTimeStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AllTimeStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AllTimeStats value)  $default,){
final _that = this;
switch (_that) {
case _AllTimeStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AllTimeStats value)?  $default,){
final _that = this;
switch (_that) {
case _AllTimeStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int seasons, @NumDoubleConverter()  double total_pf, @NumDoubleConverter()  double total_pa, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntConverter()  int games, @NumDoubleNullableConverter()  double? ppg, @NumDoubleNullableConverter()  double? papg, @NumDoubleNullableConverter()  double? win_pct, @NumIntConverter()  int playoff_appearances)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AllTimeStats() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.seasons,_that.total_pf,_that.total_pa,_that.wins,_that.losses,_that.ties,_that.games,_that.ppg,_that.papg,_that.win_pct,_that.playoff_appearances);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int seasons, @NumDoubleConverter()  double total_pf, @NumDoubleConverter()  double total_pa, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntConverter()  int games, @NumDoubleNullableConverter()  double? ppg, @NumDoubleNullableConverter()  double? papg, @NumDoubleNullableConverter()  double? win_pct, @NumIntConverter()  int playoff_appearances)  $default,) {final _that = this;
switch (_that) {
case _AllTimeStats():
return $default(_that.manager_id,_that.display_name,_that.seasons,_that.total_pf,_that.total_pa,_that.wins,_that.losses,_that.ties,_that.games,_that.ppg,_that.papg,_that.win_pct,_that.playoff_appearances);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String display_name, @NumIntConverter()  int seasons, @NumDoubleConverter()  double total_pf, @NumDoubleConverter()  double total_pa, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntConverter()  int games, @NumDoubleNullableConverter()  double? ppg, @NumDoubleNullableConverter()  double? papg, @NumDoubleNullableConverter()  double? win_pct, @NumIntConverter()  int playoff_appearances)?  $default,) {final _that = this;
switch (_that) {
case _AllTimeStats() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.seasons,_that.total_pf,_that.total_pa,_that.wins,_that.losses,_that.ties,_that.games,_that.ppg,_that.papg,_that.win_pct,_that.playoff_appearances);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AllTimeStats implements AllTimeStats {
  const _AllTimeStats({required this.manager_id, required this.display_name, @NumIntConverter() required this.seasons, @NumDoubleConverter() required this.total_pf, @NumDoubleConverter() required this.total_pa, @NumIntConverter() required this.wins, @NumIntConverter() required this.losses, @NumIntConverter() required this.ties, @NumIntConverter() required this.games, @NumDoubleNullableConverter() this.ppg, @NumDoubleNullableConverter() this.papg, @NumDoubleNullableConverter() this.win_pct, @NumIntConverter() required this.playoff_appearances});
  factory _AllTimeStats.fromJson(Map<String, dynamic> json) => _$AllTimeStatsFromJson(json);

@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int seasons;
@override@NumDoubleConverter() final  double total_pf;
@override@NumDoubleConverter() final  double total_pa;
@override@NumIntConverter() final  int wins;
@override@NumIntConverter() final  int losses;
@override@NumIntConverter() final  int ties;
@override@NumIntConverter() final  int games;
@override@NumDoubleNullableConverter() final  double? ppg;
@override@NumDoubleNullableConverter() final  double? papg;
@override@NumDoubleNullableConverter() final  double? win_pct;
@override@NumIntConverter() final  int playoff_appearances;

/// Create a copy of AllTimeStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllTimeStatsCopyWith<_AllTimeStats> get copyWith => __$AllTimeStatsCopyWithImpl<_AllTimeStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AllTimeStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AllTimeStats&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.seasons, seasons) || other.seasons == seasons)&&(identical(other.total_pf, total_pf) || other.total_pf == total_pf)&&(identical(other.total_pa, total_pa) || other.total_pa == total_pa)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.games, games) || other.games == games)&&(identical(other.ppg, ppg) || other.ppg == ppg)&&(identical(other.papg, papg) || other.papg == papg)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct)&&(identical(other.playoff_appearances, playoff_appearances) || other.playoff_appearances == playoff_appearances));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,seasons,total_pf,total_pa,wins,losses,ties,games,ppg,papg,win_pct,playoff_appearances);

@override
String toString() {
  return 'AllTimeStats(manager_id: $manager_id, display_name: $display_name, seasons: $seasons, total_pf: $total_pf, total_pa: $total_pa, wins: $wins, losses: $losses, ties: $ties, games: $games, ppg: $ppg, papg: $papg, win_pct: $win_pct, playoff_appearances: $playoff_appearances)';
}


}

/// @nodoc
abstract mixin class _$AllTimeStatsCopyWith<$Res> implements $AllTimeStatsCopyWith<$Res> {
  factory _$AllTimeStatsCopyWith(_AllTimeStats value, $Res Function(_AllTimeStats) _then) = __$AllTimeStatsCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int seasons,@NumDoubleConverter() double total_pf,@NumDoubleConverter() double total_pa,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumIntConverter() int games,@NumDoubleNullableConverter() double? ppg,@NumDoubleNullableConverter() double? papg,@NumDoubleNullableConverter() double? win_pct,@NumIntConverter() int playoff_appearances
});




}
/// @nodoc
class __$AllTimeStatsCopyWithImpl<$Res>
    implements _$AllTimeStatsCopyWith<$Res> {
  __$AllTimeStatsCopyWithImpl(this._self, this._then);

  final _AllTimeStats _self;
  final $Res Function(_AllTimeStats) _then;

/// Create a copy of AllTimeStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? display_name = null,Object? seasons = null,Object? total_pf = null,Object? total_pa = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? games = null,Object? ppg = freezed,Object? papg = freezed,Object? win_pct = freezed,Object? playoff_appearances = null,}) {
  return _then(_AllTimeStats(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as int,total_pf: null == total_pf ? _self.total_pf : total_pf // ignore: cast_nullable_to_non_nullable
as double,total_pa: null == total_pa ? _self.total_pa : total_pa // ignore: cast_nullable_to_non_nullable
as double,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,ppg: freezed == ppg ? _self.ppg : ppg // ignore: cast_nullable_to_non_nullable
as double?,papg: freezed == papg ? _self.papg : papg // ignore: cast_nullable_to_non_nullable
as double?,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,playoff_appearances: null == playoff_appearances ? _self.playoff_appearances : playoff_appearances // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

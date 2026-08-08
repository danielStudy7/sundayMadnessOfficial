// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goat_ranking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GoatRanking {

 String get manager_id; String get display_name;@NumIntConverter() int get championships;@NumDoubleNullableConverter() double? get win_pct;@NumDoubleNullableConverter() double? get ppg;@NumIntConverter() int get playoff_appearances;@NumDoubleConverter() double get goat_score;
/// Create a copy of GoatRanking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoatRankingCopyWith<GoatRanking> get copyWith => _$GoatRankingCopyWithImpl<GoatRanking>(this as GoatRanking, _$identity);

  /// Serializes this GoatRanking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GoatRanking&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.championships, championships) || other.championships == championships)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct)&&(identical(other.ppg, ppg) || other.ppg == ppg)&&(identical(other.playoff_appearances, playoff_appearances) || other.playoff_appearances == playoff_appearances)&&(identical(other.goat_score, goat_score) || other.goat_score == goat_score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,championships,win_pct,ppg,playoff_appearances,goat_score);

@override
String toString() {
  return 'GoatRanking(manager_id: $manager_id, display_name: $display_name, championships: $championships, win_pct: $win_pct, ppg: $ppg, playoff_appearances: $playoff_appearances, goat_score: $goat_score)';
}


}

/// @nodoc
abstract mixin class $GoatRankingCopyWith<$Res>  {
  factory $GoatRankingCopyWith(GoatRanking value, $Res Function(GoatRanking) _then) = _$GoatRankingCopyWithImpl;
@useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int championships,@NumDoubleNullableConverter() double? win_pct,@NumDoubleNullableConverter() double? ppg,@NumIntConverter() int playoff_appearances,@NumDoubleConverter() double goat_score
});




}
/// @nodoc
class _$GoatRankingCopyWithImpl<$Res>
    implements $GoatRankingCopyWith<$Res> {
  _$GoatRankingCopyWithImpl(this._self, this._then);

  final GoatRanking _self;
  final $Res Function(GoatRanking) _then;

/// Create a copy of GoatRanking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? display_name = null,Object? championships = null,Object? win_pct = freezed,Object? ppg = freezed,Object? playoff_appearances = null,Object? goat_score = null,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,ppg: freezed == ppg ? _self.ppg : ppg // ignore: cast_nullable_to_non_nullable
as double?,playoff_appearances: null == playoff_appearances ? _self.playoff_appearances : playoff_appearances // ignore: cast_nullable_to_non_nullable
as int,goat_score: null == goat_score ? _self.goat_score : goat_score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [GoatRanking].
extension GoatRankingPatterns on GoatRanking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GoatRanking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GoatRanking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GoatRanking value)  $default,){
final _that = this;
switch (_that) {
case _GoatRanking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GoatRanking value)?  $default,){
final _that = this;
switch (_that) {
case _GoatRanking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumDoubleNullableConverter()  double? win_pct, @NumDoubleNullableConverter()  double? ppg, @NumIntConverter()  int playoff_appearances, @NumDoubleConverter()  double goat_score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GoatRanking() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.championships,_that.win_pct,_that.ppg,_that.playoff_appearances,_that.goat_score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumDoubleNullableConverter()  double? win_pct, @NumDoubleNullableConverter()  double? ppg, @NumIntConverter()  int playoff_appearances, @NumDoubleConverter()  double goat_score)  $default,) {final _that = this;
switch (_that) {
case _GoatRanking():
return $default(_that.manager_id,_that.display_name,_that.championships,_that.win_pct,_that.ppg,_that.playoff_appearances,_that.goat_score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String display_name, @NumIntConverter()  int championships, @NumDoubleNullableConverter()  double? win_pct, @NumDoubleNullableConverter()  double? ppg, @NumIntConverter()  int playoff_appearances, @NumDoubleConverter()  double goat_score)?  $default,) {final _that = this;
switch (_that) {
case _GoatRanking() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.championships,_that.win_pct,_that.ppg,_that.playoff_appearances,_that.goat_score);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GoatRanking implements GoatRanking {
  const _GoatRanking({required this.manager_id, required this.display_name, @NumIntConverter() required this.championships, @NumDoubleNullableConverter() this.win_pct, @NumDoubleNullableConverter() this.ppg, @NumIntConverter() required this.playoff_appearances, @NumDoubleConverter() required this.goat_score});
  factory _GoatRanking.fromJson(Map<String, dynamic> json) => _$GoatRankingFromJson(json);

@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int championships;
@override@NumDoubleNullableConverter() final  double? win_pct;
@override@NumDoubleNullableConverter() final  double? ppg;
@override@NumIntConverter() final  int playoff_appearances;
@override@NumDoubleConverter() final  double goat_score;

/// Create a copy of GoatRanking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GoatRankingCopyWith<_GoatRanking> get copyWith => __$GoatRankingCopyWithImpl<_GoatRanking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GoatRankingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GoatRanking&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.championships, championships) || other.championships == championships)&&(identical(other.win_pct, win_pct) || other.win_pct == win_pct)&&(identical(other.ppg, ppg) || other.ppg == ppg)&&(identical(other.playoff_appearances, playoff_appearances) || other.playoff_appearances == playoff_appearances)&&(identical(other.goat_score, goat_score) || other.goat_score == goat_score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,championships,win_pct,ppg,playoff_appearances,goat_score);

@override
String toString() {
  return 'GoatRanking(manager_id: $manager_id, display_name: $display_name, championships: $championships, win_pct: $win_pct, ppg: $ppg, playoff_appearances: $playoff_appearances, goat_score: $goat_score)';
}


}

/// @nodoc
abstract mixin class _$GoatRankingCopyWith<$Res> implements $GoatRankingCopyWith<$Res> {
  factory _$GoatRankingCopyWith(_GoatRanking value, $Res Function(_GoatRanking) _then) = __$GoatRankingCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String display_name,@NumIntConverter() int championships,@NumDoubleNullableConverter() double? win_pct,@NumDoubleNullableConverter() double? ppg,@NumIntConverter() int playoff_appearances,@NumDoubleConverter() double goat_score
});




}
/// @nodoc
class __$GoatRankingCopyWithImpl<$Res>
    implements _$GoatRankingCopyWith<$Res> {
  __$GoatRankingCopyWithImpl(this._self, this._then);

  final _GoatRanking _self;
  final $Res Function(_GoatRanking) _then;

/// Create a copy of GoatRanking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? display_name = null,Object? championships = null,Object? win_pct = freezed,Object? ppg = freezed,Object? playoff_appearances = null,Object? goat_score = null,}) {
  return _then(_GoatRanking(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,championships: null == championships ? _self.championships : championships // ignore: cast_nullable_to_non_nullable
as int,win_pct: freezed == win_pct ? _self.win_pct : win_pct // ignore: cast_nullable_to_non_nullable
as double?,ppg: freezed == ppg ? _self.ppg : ppg // ignore: cast_nullable_to_non_nullable
as double?,playoff_appearances: null == playoff_appearances ? _self.playoff_appearances : playoff_appearances // ignore: cast_nullable_to_non_nullable
as int,goat_score: null == goat_score ? _self.goat_score : goat_score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on

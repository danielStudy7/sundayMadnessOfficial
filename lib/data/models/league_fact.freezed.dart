// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'league_fact.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeagueFact {

 String get league_id; String get category; String? get manager_id;@NumIntNullableConverter() int? get year; String get fact;
/// Create a copy of LeagueFact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeagueFactCopyWith<LeagueFact> get copyWith => _$LeagueFactCopyWithImpl<LeagueFact>(this as LeagueFact, _$identity);

  /// Serializes this LeagueFact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeagueFact&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.category, category) || other.category == category)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.fact, fact) || other.fact == fact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,league_id,category,manager_id,year,fact);

@override
String toString() {
  return 'LeagueFact(league_id: $league_id, category: $category, manager_id: $manager_id, year: $year, fact: $fact)';
}


}

/// @nodoc
abstract mixin class $LeagueFactCopyWith<$Res>  {
  factory $LeagueFactCopyWith(LeagueFact value, $Res Function(LeagueFact) _then) = _$LeagueFactCopyWithImpl;
@useResult
$Res call({
 String league_id, String category, String? manager_id,@NumIntNullableConverter() int? year, String fact
});




}
/// @nodoc
class _$LeagueFactCopyWithImpl<$Res>
    implements $LeagueFactCopyWith<$Res> {
  _$LeagueFactCopyWithImpl(this._self, this._then);

  final LeagueFact _self;
  final $Res Function(LeagueFact) _then;

/// Create a copy of LeagueFact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? league_id = null,Object? category = null,Object? manager_id = freezed,Object? year = freezed,Object? fact = null,}) {
  return _then(_self.copyWith(
league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,manager_id: freezed == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,fact: null == fact ? _self.fact : fact // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LeagueFact].
extension LeagueFactPatterns on LeagueFact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeagueFact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeagueFact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeagueFact value)  $default,){
final _that = this;
switch (_that) {
case _LeagueFact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeagueFact value)?  $default,){
final _that = this;
switch (_that) {
case _LeagueFact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String league_id,  String category,  String? manager_id, @NumIntNullableConverter()  int? year,  String fact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeagueFact() when $default != null:
return $default(_that.league_id,_that.category,_that.manager_id,_that.year,_that.fact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String league_id,  String category,  String? manager_id, @NumIntNullableConverter()  int? year,  String fact)  $default,) {final _that = this;
switch (_that) {
case _LeagueFact():
return $default(_that.league_id,_that.category,_that.manager_id,_that.year,_that.fact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String league_id,  String category,  String? manager_id, @NumIntNullableConverter()  int? year,  String fact)?  $default,) {final _that = this;
switch (_that) {
case _LeagueFact() when $default != null:
return $default(_that.league_id,_that.category,_that.manager_id,_that.year,_that.fact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LeagueFact implements LeagueFact {
  const _LeagueFact({required this.league_id, required this.category, this.manager_id, @NumIntNullableConverter() this.year, required this.fact});
  factory _LeagueFact.fromJson(Map<String, dynamic> json) => _$LeagueFactFromJson(json);

@override final  String league_id;
@override final  String category;
@override final  String? manager_id;
@override@NumIntNullableConverter() final  int? year;
@override final  String fact;

/// Create a copy of LeagueFact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeagueFactCopyWith<_LeagueFact> get copyWith => __$LeagueFactCopyWithImpl<_LeagueFact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LeagueFactToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeagueFact&&(identical(other.league_id, league_id) || other.league_id == league_id)&&(identical(other.category, category) || other.category == category)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.year, year) || other.year == year)&&(identical(other.fact, fact) || other.fact == fact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,league_id,category,manager_id,year,fact);

@override
String toString() {
  return 'LeagueFact(league_id: $league_id, category: $category, manager_id: $manager_id, year: $year, fact: $fact)';
}


}

/// @nodoc
abstract mixin class _$LeagueFactCopyWith<$Res> implements $LeagueFactCopyWith<$Res> {
  factory _$LeagueFactCopyWith(_LeagueFact value, $Res Function(_LeagueFact) _then) = __$LeagueFactCopyWithImpl;
@override @useResult
$Res call({
 String league_id, String category, String? manager_id,@NumIntNullableConverter() int? year, String fact
});




}
/// @nodoc
class __$LeagueFactCopyWithImpl<$Res>
    implements _$LeagueFactCopyWith<$Res> {
  __$LeagueFactCopyWithImpl(this._self, this._then);

  final _LeagueFact _self;
  final $Res Function(_LeagueFact) _then;

/// Create a copy of LeagueFact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? league_id = null,Object? category = null,Object? manager_id = freezed,Object? year = freezed,Object? fact = null,}) {
  return _then(_LeagueFact(
league_id: null == league_id ? _self.league_id : league_id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,manager_id: freezed == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,fact: null == fact ? _self.fact : fact // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'season_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SeasonEntry {

 String get id; String get season_id; String get manager_id;@NumDoubleConverter() double get points_for;@NumDoubleConverter() double get points_against;@NumIntConverter() int get wins;@NumIntConverter() int get losses;@NumIntConverter() int get ties;@NumIntNullableConverter() int? get regular_season_rank;@NumIntNullableConverter() int? get final_rank; bool get made_playoffs; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of SeasonEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonEntryCopyWith<SeasonEntry> get copyWith => _$SeasonEntryCopyWithImpl<SeasonEntry>(this as SeasonEntry, _$identity);

  /// Serializes this SeasonEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.points_for, points_for) || other.points_for == points_for)&&(identical(other.points_against, points_against) || other.points_against == points_against)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.regular_season_rank, regular_season_rank) || other.regular_season_rank == regular_season_rank)&&(identical(other.final_rank, final_rank) || other.final_rank == final_rank)&&(identical(other.made_playoffs, made_playoffs) || other.made_playoffs == made_playoffs)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,season_id,manager_id,points_for,points_against,wins,losses,ties,regular_season_rank,final_rank,made_playoffs,created_at,updated_at);

@override
String toString() {
  return 'SeasonEntry(id: $id, season_id: $season_id, manager_id: $manager_id, points_for: $points_for, points_against: $points_against, wins: $wins, losses: $losses, ties: $ties, regular_season_rank: $regular_season_rank, final_rank: $final_rank, made_playoffs: $made_playoffs, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $SeasonEntryCopyWith<$Res>  {
  factory $SeasonEntryCopyWith(SeasonEntry value, $Res Function(SeasonEntry) _then) = _$SeasonEntryCopyWithImpl;
@useResult
$Res call({
 String id, String season_id, String manager_id,@NumDoubleConverter() double points_for,@NumDoubleConverter() double points_against,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumIntNullableConverter() int? regular_season_rank,@NumIntNullableConverter() int? final_rank, bool made_playoffs, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$SeasonEntryCopyWithImpl<$Res>
    implements $SeasonEntryCopyWith<$Res> {
  _$SeasonEntryCopyWithImpl(this._self, this._then);

  final SeasonEntry _self;
  final $Res Function(SeasonEntry) _then;

/// Create a copy of SeasonEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? season_id = null,Object? manager_id = null,Object? points_for = null,Object? points_against = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? regular_season_rank = freezed,Object? final_rank = freezed,Object? made_playoffs = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,points_for: null == points_for ? _self.points_for : points_for // ignore: cast_nullable_to_non_nullable
as double,points_against: null == points_against ? _self.points_against : points_against // ignore: cast_nullable_to_non_nullable
as double,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,regular_season_rank: freezed == regular_season_rank ? _self.regular_season_rank : regular_season_rank // ignore: cast_nullable_to_non_nullable
as int?,final_rank: freezed == final_rank ? _self.final_rank : final_rank // ignore: cast_nullable_to_non_nullable
as int?,made_playoffs: null == made_playoffs ? _self.made_playoffs : made_playoffs // ignore: cast_nullable_to_non_nullable
as bool,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SeasonEntry].
extension SeasonEntryPatterns on SeasonEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonEntry value)  $default,){
final _that = this;
switch (_that) {
case _SeasonEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonEntry value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String season_id,  String manager_id, @NumDoubleConverter()  double points_for, @NumDoubleConverter()  double points_against, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntNullableConverter()  int? regular_season_rank, @NumIntNullableConverter()  int? final_rank,  bool made_playoffs,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonEntry() when $default != null:
return $default(_that.id,_that.season_id,_that.manager_id,_that.points_for,_that.points_against,_that.wins,_that.losses,_that.ties,_that.regular_season_rank,_that.final_rank,_that.made_playoffs,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String season_id,  String manager_id, @NumDoubleConverter()  double points_for, @NumDoubleConverter()  double points_against, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntNullableConverter()  int? regular_season_rank, @NumIntNullableConverter()  int? final_rank,  bool made_playoffs,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _SeasonEntry():
return $default(_that.id,_that.season_id,_that.manager_id,_that.points_for,_that.points_against,_that.wins,_that.losses,_that.ties,_that.regular_season_rank,_that.final_rank,_that.made_playoffs,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String season_id,  String manager_id, @NumDoubleConverter()  double points_for, @NumDoubleConverter()  double points_against, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumIntNullableConverter()  int? regular_season_rank, @NumIntNullableConverter()  int? final_rank,  bool made_playoffs,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _SeasonEntry() when $default != null:
return $default(_that.id,_that.season_id,_that.manager_id,_that.points_for,_that.points_against,_that.wins,_that.losses,_that.ties,_that.regular_season_rank,_that.final_rank,_that.made_playoffs,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SeasonEntry implements SeasonEntry {
  const _SeasonEntry({required this.id, required this.season_id, required this.manager_id, @NumDoubleConverter() this.points_for = 0, @NumDoubleConverter() this.points_against = 0, @NumIntConverter() this.wins = 0, @NumIntConverter() this.losses = 0, @NumIntConverter() this.ties = 0, @NumIntNullableConverter() this.regular_season_rank, @NumIntNullableConverter() this.final_rank, this.made_playoffs = false, this.created_at, this.updated_at});
  factory _SeasonEntry.fromJson(Map<String, dynamic> json) => _$SeasonEntryFromJson(json);

@override final  String id;
@override final  String season_id;
@override final  String manager_id;
@override@JsonKey()@NumDoubleConverter() final  double points_for;
@override@JsonKey()@NumDoubleConverter() final  double points_against;
@override@JsonKey()@NumIntConverter() final  int wins;
@override@JsonKey()@NumIntConverter() final  int losses;
@override@JsonKey()@NumIntConverter() final  int ties;
@override@NumIntNullableConverter() final  int? regular_season_rank;
@override@NumIntNullableConverter() final  int? final_rank;
@override@JsonKey() final  bool made_playoffs;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of SeasonEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonEntryCopyWith<_SeasonEntry> get copyWith => __$SeasonEntryCopyWithImpl<_SeasonEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeasonEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.points_for, points_for) || other.points_for == points_for)&&(identical(other.points_against, points_against) || other.points_against == points_against)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.regular_season_rank, regular_season_rank) || other.regular_season_rank == regular_season_rank)&&(identical(other.final_rank, final_rank) || other.final_rank == final_rank)&&(identical(other.made_playoffs, made_playoffs) || other.made_playoffs == made_playoffs)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,season_id,manager_id,points_for,points_against,wins,losses,ties,regular_season_rank,final_rank,made_playoffs,created_at,updated_at);

@override
String toString() {
  return 'SeasonEntry(id: $id, season_id: $season_id, manager_id: $manager_id, points_for: $points_for, points_against: $points_against, wins: $wins, losses: $losses, ties: $ties, regular_season_rank: $regular_season_rank, final_rank: $final_rank, made_playoffs: $made_playoffs, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$SeasonEntryCopyWith<$Res> implements $SeasonEntryCopyWith<$Res> {
  factory _$SeasonEntryCopyWith(_SeasonEntry value, $Res Function(_SeasonEntry) _then) = __$SeasonEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, String season_id, String manager_id,@NumDoubleConverter() double points_for,@NumDoubleConverter() double points_against,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumIntNullableConverter() int? regular_season_rank,@NumIntNullableConverter() int? final_rank, bool made_playoffs, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$SeasonEntryCopyWithImpl<$Res>
    implements _$SeasonEntryCopyWith<$Res> {
  __$SeasonEntryCopyWithImpl(this._self, this._then);

  final _SeasonEntry _self;
  final $Res Function(_SeasonEntry) _then;

/// Create a copy of SeasonEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? season_id = null,Object? manager_id = null,Object? points_for = null,Object? points_against = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? regular_season_rank = freezed,Object? final_rank = freezed,Object? made_playoffs = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_SeasonEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,points_for: null == points_for ? _self.points_for : points_for // ignore: cast_nullable_to_non_nullable
as double,points_against: null == points_against ? _self.points_against : points_against // ignore: cast_nullable_to_non_nullable
as double,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,regular_season_rank: freezed == regular_season_rank ? _self.regular_season_rank : regular_season_rank // ignore: cast_nullable_to_non_nullable
as int?,final_rank: freezed == final_rank ? _self.final_rank : final_rank // ignore: cast_nullable_to_non_nullable
as int?,made_playoffs: null == made_playoffs ? _self.made_playoffs : made_playoffs // ignore: cast_nullable_to_non_nullable
as bool,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

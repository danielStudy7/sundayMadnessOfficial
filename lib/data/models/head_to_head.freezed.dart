// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'head_to_head.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HeadToHead {

 String get manager_id; String get opponent_id;@NumIntConverter() int get games;@NumIntConverter() int get wins;@NumIntConverter() int get losses;@NumIntConverter() int get ties;@NumDoubleNullableConverter() double? get avg_pf;@NumDoubleNullableConverter() double? get avg_pa;@NumDoubleNullableConverter() double? get biggest_win_margin;
/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HeadToHeadCopyWith<HeadToHead> get copyWith => _$HeadToHeadCopyWithImpl<HeadToHead>(this as HeadToHead, _$identity);

  /// Serializes this HeadToHead to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HeadToHead&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.opponent_id, opponent_id) || other.opponent_id == opponent_id)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.avg_pf, avg_pf) || other.avg_pf == avg_pf)&&(identical(other.avg_pa, avg_pa) || other.avg_pa == avg_pa)&&(identical(other.biggest_win_margin, biggest_win_margin) || other.biggest_win_margin == biggest_win_margin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,opponent_id,games,wins,losses,ties,avg_pf,avg_pa,biggest_win_margin);

@override
String toString() {
  return 'HeadToHead(manager_id: $manager_id, opponent_id: $opponent_id, games: $games, wins: $wins, losses: $losses, ties: $ties, avg_pf: $avg_pf, avg_pa: $avg_pa, biggest_win_margin: $biggest_win_margin)';
}


}

/// @nodoc
abstract mixin class $HeadToHeadCopyWith<$Res>  {
  factory $HeadToHeadCopyWith(HeadToHead value, $Res Function(HeadToHead) _then) = _$HeadToHeadCopyWithImpl;
@useResult
$Res call({
 String manager_id, String opponent_id,@NumIntConverter() int games,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumDoubleNullableConverter() double? avg_pf,@NumDoubleNullableConverter() double? avg_pa,@NumDoubleNullableConverter() double? biggest_win_margin
});




}
/// @nodoc
class _$HeadToHeadCopyWithImpl<$Res>
    implements $HeadToHeadCopyWith<$Res> {
  _$HeadToHeadCopyWithImpl(this._self, this._then);

  final HeadToHead _self;
  final $Res Function(HeadToHead) _then;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? opponent_id = null,Object? games = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? avg_pf = freezed,Object? avg_pa = freezed,Object? biggest_win_margin = freezed,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,opponent_id: null == opponent_id ? _self.opponent_id : opponent_id // ignore: cast_nullable_to_non_nullable
as String,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,avg_pf: freezed == avg_pf ? _self.avg_pf : avg_pf // ignore: cast_nullable_to_non_nullable
as double?,avg_pa: freezed == avg_pa ? _self.avg_pa : avg_pa // ignore: cast_nullable_to_non_nullable
as double?,biggest_win_margin: freezed == biggest_win_margin ? _self.biggest_win_margin : biggest_win_margin // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [HeadToHead].
extension HeadToHeadPatterns on HeadToHead {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HeadToHead value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HeadToHead value)  $default,){
final _that = this;
switch (_that) {
case _HeadToHead():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HeadToHead value)?  $default,){
final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String opponent_id, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? avg_pf, @NumDoubleNullableConverter()  double? avg_pa, @NumDoubleNullableConverter()  double? biggest_win_margin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
return $default(_that.manager_id,_that.opponent_id,_that.games,_that.wins,_that.losses,_that.ties,_that.avg_pf,_that.avg_pa,_that.biggest_win_margin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String opponent_id, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? avg_pf, @NumDoubleNullableConverter()  double? avg_pa, @NumDoubleNullableConverter()  double? biggest_win_margin)  $default,) {final _that = this;
switch (_that) {
case _HeadToHead():
return $default(_that.manager_id,_that.opponent_id,_that.games,_that.wins,_that.losses,_that.ties,_that.avg_pf,_that.avg_pa,_that.biggest_win_margin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String opponent_id, @NumIntConverter()  int games, @NumIntConverter()  int wins, @NumIntConverter()  int losses, @NumIntConverter()  int ties, @NumDoubleNullableConverter()  double? avg_pf, @NumDoubleNullableConverter()  double? avg_pa, @NumDoubleNullableConverter()  double? biggest_win_margin)?  $default,) {final _that = this;
switch (_that) {
case _HeadToHead() when $default != null:
return $default(_that.manager_id,_that.opponent_id,_that.games,_that.wins,_that.losses,_that.ties,_that.avg_pf,_that.avg_pa,_that.biggest_win_margin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HeadToHead implements HeadToHead {
  const _HeadToHead({required this.manager_id, required this.opponent_id, @NumIntConverter() required this.games, @NumIntConverter() required this.wins, @NumIntConverter() required this.losses, @NumIntConverter() required this.ties, @NumDoubleNullableConverter() this.avg_pf, @NumDoubleNullableConverter() this.avg_pa, @NumDoubleNullableConverter() this.biggest_win_margin});
  factory _HeadToHead.fromJson(Map<String, dynamic> json) => _$HeadToHeadFromJson(json);

@override final  String manager_id;
@override final  String opponent_id;
@override@NumIntConverter() final  int games;
@override@NumIntConverter() final  int wins;
@override@NumIntConverter() final  int losses;
@override@NumIntConverter() final  int ties;
@override@NumDoubleNullableConverter() final  double? avg_pf;
@override@NumDoubleNullableConverter() final  double? avg_pa;
@override@NumDoubleNullableConverter() final  double? biggest_win_margin;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HeadToHeadCopyWith<_HeadToHead> get copyWith => __$HeadToHeadCopyWithImpl<_HeadToHead>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HeadToHeadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HeadToHead&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.opponent_id, opponent_id) || other.opponent_id == opponent_id)&&(identical(other.games, games) || other.games == games)&&(identical(other.wins, wins) || other.wins == wins)&&(identical(other.losses, losses) || other.losses == losses)&&(identical(other.ties, ties) || other.ties == ties)&&(identical(other.avg_pf, avg_pf) || other.avg_pf == avg_pf)&&(identical(other.avg_pa, avg_pa) || other.avg_pa == avg_pa)&&(identical(other.biggest_win_margin, biggest_win_margin) || other.biggest_win_margin == biggest_win_margin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,opponent_id,games,wins,losses,ties,avg_pf,avg_pa,biggest_win_margin);

@override
String toString() {
  return 'HeadToHead(manager_id: $manager_id, opponent_id: $opponent_id, games: $games, wins: $wins, losses: $losses, ties: $ties, avg_pf: $avg_pf, avg_pa: $avg_pa, biggest_win_margin: $biggest_win_margin)';
}


}

/// @nodoc
abstract mixin class _$HeadToHeadCopyWith<$Res> implements $HeadToHeadCopyWith<$Res> {
  factory _$HeadToHeadCopyWith(_HeadToHead value, $Res Function(_HeadToHead) _then) = __$HeadToHeadCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String opponent_id,@NumIntConverter() int games,@NumIntConverter() int wins,@NumIntConverter() int losses,@NumIntConverter() int ties,@NumDoubleNullableConverter() double? avg_pf,@NumDoubleNullableConverter() double? avg_pa,@NumDoubleNullableConverter() double? biggest_win_margin
});




}
/// @nodoc
class __$HeadToHeadCopyWithImpl<$Res>
    implements _$HeadToHeadCopyWith<$Res> {
  __$HeadToHeadCopyWithImpl(this._self, this._then);

  final _HeadToHead _self;
  final $Res Function(_HeadToHead) _then;

/// Create a copy of HeadToHead
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? opponent_id = null,Object? games = null,Object? wins = null,Object? losses = null,Object? ties = null,Object? avg_pf = freezed,Object? avg_pa = freezed,Object? biggest_win_margin = freezed,}) {
  return _then(_HeadToHead(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,opponent_id: null == opponent_id ? _self.opponent_id : opponent_id // ignore: cast_nullable_to_non_nullable
as String,games: null == games ? _self.games : games // ignore: cast_nullable_to_non_nullable
as int,wins: null == wins ? _self.wins : wins // ignore: cast_nullable_to_non_nullable
as int,losses: null == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as int,ties: null == ties ? _self.ties : ties // ignore: cast_nullable_to_non_nullable
as int,avg_pf: freezed == avg_pf ? _self.avg_pf : avg_pf // ignore: cast_nullable_to_non_nullable
as double?,avg_pa: freezed == avg_pa ? _self.avg_pa : avg_pa // ignore: cast_nullable_to_non_nullable
as double?,biggest_win_margin: freezed == biggest_win_margin ? _self.biggest_win_margin : biggest_win_margin // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

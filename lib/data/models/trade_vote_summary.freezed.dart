// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_vote_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeVoteSummary {

 String get trade_id; String get season_id;@NumIntConverter() int get total_votes;@NumIntConverter() int get votes_fair; bool? get has_voted;
/// Create a copy of TradeVoteSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeVoteSummaryCopyWith<TradeVoteSummary> get copyWith => _$TradeVoteSummaryCopyWithImpl<TradeVoteSummary>(this as TradeVoteSummary, _$identity);

  /// Serializes this TradeVoteSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeVoteSummary&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.total_votes, total_votes) || other.total_votes == total_votes)&&(identical(other.votes_fair, votes_fair) || other.votes_fair == votes_fair)&&(identical(other.has_voted, has_voted) || other.has_voted == has_voted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,total_votes,votes_fair,has_voted);

@override
String toString() {
  return 'TradeVoteSummary(trade_id: $trade_id, season_id: $season_id, total_votes: $total_votes, votes_fair: $votes_fair, has_voted: $has_voted)';
}


}

/// @nodoc
abstract mixin class $TradeVoteSummaryCopyWith<$Res>  {
  factory $TradeVoteSummaryCopyWith(TradeVoteSummary value, $Res Function(TradeVoteSummary) _then) = _$TradeVoteSummaryCopyWithImpl;
@useResult
$Res call({
 String trade_id, String season_id,@NumIntConverter() int total_votes,@NumIntConverter() int votes_fair, bool? has_voted
});




}
/// @nodoc
class _$TradeVoteSummaryCopyWithImpl<$Res>
    implements $TradeVoteSummaryCopyWith<$Res> {
  _$TradeVoteSummaryCopyWithImpl(this._self, this._then);

  final TradeVoteSummary _self;
  final $Res Function(TradeVoteSummary) _then;

/// Create a copy of TradeVoteSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trade_id = null,Object? season_id = null,Object? total_votes = null,Object? votes_fair = null,Object? has_voted = freezed,}) {
  return _then(_self.copyWith(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,total_votes: null == total_votes ? _self.total_votes : total_votes // ignore: cast_nullable_to_non_nullable
as int,votes_fair: null == votes_fair ? _self.votes_fair : votes_fair // ignore: cast_nullable_to_non_nullable
as int,has_voted: freezed == has_voted ? _self.has_voted : has_voted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeVoteSummary].
extension TradeVoteSummaryPatterns on TradeVoteSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeVoteSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeVoteSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeVoteSummary value)  $default,){
final _that = this;
switch (_that) {
case _TradeVoteSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeVoteSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TradeVoteSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trade_id,  String season_id, @NumIntConverter()  int total_votes, @NumIntConverter()  int votes_fair,  bool? has_voted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeVoteSummary() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.total_votes,_that.votes_fair,_that.has_voted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trade_id,  String season_id, @NumIntConverter()  int total_votes, @NumIntConverter()  int votes_fair,  bool? has_voted)  $default,) {final _that = this;
switch (_that) {
case _TradeVoteSummary():
return $default(_that.trade_id,_that.season_id,_that.total_votes,_that.votes_fair,_that.has_voted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trade_id,  String season_id, @NumIntConverter()  int total_votes, @NumIntConverter()  int votes_fair,  bool? has_voted)?  $default,) {final _that = this;
switch (_that) {
case _TradeVoteSummary() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.total_votes,_that.votes_fair,_that.has_voted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeVoteSummary implements TradeVoteSummary {
  const _TradeVoteSummary({required this.trade_id, required this.season_id, @NumIntConverter() required this.total_votes, @NumIntConverter() required this.votes_fair, this.has_voted});
  factory _TradeVoteSummary.fromJson(Map<String, dynamic> json) => _$TradeVoteSummaryFromJson(json);

@override final  String trade_id;
@override final  String season_id;
@override@NumIntConverter() final  int total_votes;
@override@NumIntConverter() final  int votes_fair;
@override final  bool? has_voted;

/// Create a copy of TradeVoteSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeVoteSummaryCopyWith<_TradeVoteSummary> get copyWith => __$TradeVoteSummaryCopyWithImpl<_TradeVoteSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeVoteSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeVoteSummary&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.total_votes, total_votes) || other.total_votes == total_votes)&&(identical(other.votes_fair, votes_fair) || other.votes_fair == votes_fair)&&(identical(other.has_voted, has_voted) || other.has_voted == has_voted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,total_votes,votes_fair,has_voted);

@override
String toString() {
  return 'TradeVoteSummary(trade_id: $trade_id, season_id: $season_id, total_votes: $total_votes, votes_fair: $votes_fair, has_voted: $has_voted)';
}


}

/// @nodoc
abstract mixin class _$TradeVoteSummaryCopyWith<$Res> implements $TradeVoteSummaryCopyWith<$Res> {
  factory _$TradeVoteSummaryCopyWith(_TradeVoteSummary value, $Res Function(_TradeVoteSummary) _then) = __$TradeVoteSummaryCopyWithImpl;
@override @useResult
$Res call({
 String trade_id, String season_id,@NumIntConverter() int total_votes,@NumIntConverter() int votes_fair, bool? has_voted
});




}
/// @nodoc
class __$TradeVoteSummaryCopyWithImpl<$Res>
    implements _$TradeVoteSummaryCopyWith<$Res> {
  __$TradeVoteSummaryCopyWithImpl(this._self, this._then);

  final _TradeVoteSummary _self;
  final $Res Function(_TradeVoteSummary) _then;

/// Create a copy of TradeVoteSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trade_id = null,Object? season_id = null,Object? total_votes = null,Object? votes_fair = null,Object? has_voted = freezed,}) {
  return _then(_TradeVoteSummary(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,total_votes: null == total_votes ? _self.total_votes : total_votes // ignore: cast_nullable_to_non_nullable
as int,votes_fair: null == votes_fair ? _self.votes_fair : votes_fair // ignore: cast_nullable_to_non_nullable
as int,has_voted: freezed == has_voted ? _self.has_voted : has_voted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on

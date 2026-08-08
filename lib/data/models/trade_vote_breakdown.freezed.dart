// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_vote_breakdown.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeVoteBreakdown {

 String get trade_id; String? get winner_manager_id; String get label;@NumIntConverter() int get votes;@NumDoubleConverter() double get pct;
/// Create a copy of TradeVoteBreakdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeVoteBreakdownCopyWith<TradeVoteBreakdown> get copyWith => _$TradeVoteBreakdownCopyWithImpl<TradeVoteBreakdown>(this as TradeVoteBreakdown, _$identity);

  /// Serializes this TradeVoteBreakdown to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeVoteBreakdown&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.winner_manager_id, winner_manager_id) || other.winner_manager_id == winner_manager_id)&&(identical(other.label, label) || other.label == label)&&(identical(other.votes, votes) || other.votes == votes)&&(identical(other.pct, pct) || other.pct == pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,winner_manager_id,label,votes,pct);

@override
String toString() {
  return 'TradeVoteBreakdown(trade_id: $trade_id, winner_manager_id: $winner_manager_id, label: $label, votes: $votes, pct: $pct)';
}


}

/// @nodoc
abstract mixin class $TradeVoteBreakdownCopyWith<$Res>  {
  factory $TradeVoteBreakdownCopyWith(TradeVoteBreakdown value, $Res Function(TradeVoteBreakdown) _then) = _$TradeVoteBreakdownCopyWithImpl;
@useResult
$Res call({
 String trade_id, String? winner_manager_id, String label,@NumIntConverter() int votes,@NumDoubleConverter() double pct
});




}
/// @nodoc
class _$TradeVoteBreakdownCopyWithImpl<$Res>
    implements $TradeVoteBreakdownCopyWith<$Res> {
  _$TradeVoteBreakdownCopyWithImpl(this._self, this._then);

  final TradeVoteBreakdown _self;
  final $Res Function(TradeVoteBreakdown) _then;

/// Create a copy of TradeVoteBreakdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trade_id = null,Object? winner_manager_id = freezed,Object? label = null,Object? votes = null,Object? pct = null,}) {
  return _then(_self.copyWith(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,winner_manager_id: freezed == winner_manager_id ? _self.winner_manager_id : winner_manager_id // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,votes: null == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int,pct: null == pct ? _self.pct : pct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeVoteBreakdown].
extension TradeVoteBreakdownPatterns on TradeVoteBreakdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeVoteBreakdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeVoteBreakdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeVoteBreakdown value)  $default,){
final _that = this;
switch (_that) {
case _TradeVoteBreakdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeVoteBreakdown value)?  $default,){
final _that = this;
switch (_that) {
case _TradeVoteBreakdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trade_id,  String? winner_manager_id,  String label, @NumIntConverter()  int votes, @NumDoubleConverter()  double pct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeVoteBreakdown() when $default != null:
return $default(_that.trade_id,_that.winner_manager_id,_that.label,_that.votes,_that.pct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trade_id,  String? winner_manager_id,  String label, @NumIntConverter()  int votes, @NumDoubleConverter()  double pct)  $default,) {final _that = this;
switch (_that) {
case _TradeVoteBreakdown():
return $default(_that.trade_id,_that.winner_manager_id,_that.label,_that.votes,_that.pct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trade_id,  String? winner_manager_id,  String label, @NumIntConverter()  int votes, @NumDoubleConverter()  double pct)?  $default,) {final _that = this;
switch (_that) {
case _TradeVoteBreakdown() when $default != null:
return $default(_that.trade_id,_that.winner_manager_id,_that.label,_that.votes,_that.pct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeVoteBreakdown implements TradeVoteBreakdown {
  const _TradeVoteBreakdown({required this.trade_id, this.winner_manager_id, required this.label, @NumIntConverter() required this.votes, @NumDoubleConverter() required this.pct});
  factory _TradeVoteBreakdown.fromJson(Map<String, dynamic> json) => _$TradeVoteBreakdownFromJson(json);

@override final  String trade_id;
@override final  String? winner_manager_id;
@override final  String label;
@override@NumIntConverter() final  int votes;
@override@NumDoubleConverter() final  double pct;

/// Create a copy of TradeVoteBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeVoteBreakdownCopyWith<_TradeVoteBreakdown> get copyWith => __$TradeVoteBreakdownCopyWithImpl<_TradeVoteBreakdown>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeVoteBreakdownToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeVoteBreakdown&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.winner_manager_id, winner_manager_id) || other.winner_manager_id == winner_manager_id)&&(identical(other.label, label) || other.label == label)&&(identical(other.votes, votes) || other.votes == votes)&&(identical(other.pct, pct) || other.pct == pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,winner_manager_id,label,votes,pct);

@override
String toString() {
  return 'TradeVoteBreakdown(trade_id: $trade_id, winner_manager_id: $winner_manager_id, label: $label, votes: $votes, pct: $pct)';
}


}

/// @nodoc
abstract mixin class _$TradeVoteBreakdownCopyWith<$Res> implements $TradeVoteBreakdownCopyWith<$Res> {
  factory _$TradeVoteBreakdownCopyWith(_TradeVoteBreakdown value, $Res Function(_TradeVoteBreakdown) _then) = __$TradeVoteBreakdownCopyWithImpl;
@override @useResult
$Res call({
 String trade_id, String? winner_manager_id, String label,@NumIntConverter() int votes,@NumDoubleConverter() double pct
});




}
/// @nodoc
class __$TradeVoteBreakdownCopyWithImpl<$Res>
    implements _$TradeVoteBreakdownCopyWith<$Res> {
  __$TradeVoteBreakdownCopyWithImpl(this._self, this._then);

  final _TradeVoteBreakdown _self;
  final $Res Function(_TradeVoteBreakdown) _then;

/// Create a copy of TradeVoteBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trade_id = null,Object? winner_manager_id = freezed,Object? label = null,Object? votes = null,Object? pct = null,}) {
  return _then(_TradeVoteBreakdown(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,winner_manager_id: freezed == winner_manager_id ? _self.winner_manager_id : winner_manager_id // ignore: cast_nullable_to_non_nullable
as String?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,votes: null == votes ? _self.votes : votes // ignore: cast_nullable_to_non_nullable
as int,pct: null == pct ? _self.pct : pct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_vote.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeVote {

 String get id; String get trade_id; String get voter_manager_id; String? get winner_manager_id; String? get comment; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of TradeVote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeVoteCopyWith<TradeVote> get copyWith => _$TradeVoteCopyWithImpl<TradeVote>(this as TradeVote, _$identity);

  /// Serializes this TradeVote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeVote&&(identical(other.id, id) || other.id == id)&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.voter_manager_id, voter_manager_id) || other.voter_manager_id == voter_manager_id)&&(identical(other.winner_manager_id, winner_manager_id) || other.winner_manager_id == winner_manager_id)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trade_id,voter_manager_id,winner_manager_id,comment,created_at,updated_at);

@override
String toString() {
  return 'TradeVote(id: $id, trade_id: $trade_id, voter_manager_id: $voter_manager_id, winner_manager_id: $winner_manager_id, comment: $comment, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $TradeVoteCopyWith<$Res>  {
  factory $TradeVoteCopyWith(TradeVote value, $Res Function(TradeVote) _then) = _$TradeVoteCopyWithImpl;
@useResult
$Res call({
 String id, String trade_id, String voter_manager_id, String? winner_manager_id, String? comment, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$TradeVoteCopyWithImpl<$Res>
    implements $TradeVoteCopyWith<$Res> {
  _$TradeVoteCopyWithImpl(this._self, this._then);

  final TradeVote _self;
  final $Res Function(TradeVote) _then;

/// Create a copy of TradeVote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? trade_id = null,Object? voter_manager_id = null,Object? winner_manager_id = freezed,Object? comment = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,voter_manager_id: null == voter_manager_id ? _self.voter_manager_id : voter_manager_id // ignore: cast_nullable_to_non_nullable
as String,winner_manager_id: freezed == winner_manager_id ? _self.winner_manager_id : winner_manager_id // ignore: cast_nullable_to_non_nullable
as String?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeVote].
extension TradeVotePatterns on TradeVote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeVote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeVote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeVote value)  $default,){
final _that = this;
switch (_that) {
case _TradeVote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeVote value)?  $default,){
final _that = this;
switch (_that) {
case _TradeVote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String trade_id,  String voter_manager_id,  String? winner_manager_id,  String? comment,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeVote() when $default != null:
return $default(_that.id,_that.trade_id,_that.voter_manager_id,_that.winner_manager_id,_that.comment,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String trade_id,  String voter_manager_id,  String? winner_manager_id,  String? comment,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _TradeVote():
return $default(_that.id,_that.trade_id,_that.voter_manager_id,_that.winner_manager_id,_that.comment,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String trade_id,  String voter_manager_id,  String? winner_manager_id,  String? comment,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _TradeVote() when $default != null:
return $default(_that.id,_that.trade_id,_that.voter_manager_id,_that.winner_manager_id,_that.comment,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeVote implements TradeVote {
  const _TradeVote({required this.id, required this.trade_id, required this.voter_manager_id, this.winner_manager_id, this.comment, this.created_at, this.updated_at});
  factory _TradeVote.fromJson(Map<String, dynamic> json) => _$TradeVoteFromJson(json);

@override final  String id;
@override final  String trade_id;
@override final  String voter_manager_id;
@override final  String? winner_manager_id;
@override final  String? comment;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of TradeVote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeVoteCopyWith<_TradeVote> get copyWith => __$TradeVoteCopyWithImpl<_TradeVote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeVoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeVote&&(identical(other.id, id) || other.id == id)&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.voter_manager_id, voter_manager_id) || other.voter_manager_id == voter_manager_id)&&(identical(other.winner_manager_id, winner_manager_id) || other.winner_manager_id == winner_manager_id)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trade_id,voter_manager_id,winner_manager_id,comment,created_at,updated_at);

@override
String toString() {
  return 'TradeVote(id: $id, trade_id: $trade_id, voter_manager_id: $voter_manager_id, winner_manager_id: $winner_manager_id, comment: $comment, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$TradeVoteCopyWith<$Res> implements $TradeVoteCopyWith<$Res> {
  factory _$TradeVoteCopyWith(_TradeVote value, $Res Function(_TradeVote) _then) = __$TradeVoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String trade_id, String voter_manager_id, String? winner_manager_id, String? comment, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$TradeVoteCopyWithImpl<$Res>
    implements _$TradeVoteCopyWith<$Res> {
  __$TradeVoteCopyWithImpl(this._self, this._then);

  final _TradeVote _self;
  final $Res Function(_TradeVote) _then;

/// Create a copy of TradeVote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trade_id = null,Object? voter_manager_id = null,Object? winner_manager_id = freezed,Object? comment = freezed,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_TradeVote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,voter_manager_id: null == voter_manager_id ? _self.voter_manager_id : voter_manager_id // ignore: cast_nullable_to_non_nullable
as String,winner_manager_id: freezed == winner_manager_id ? _self.winner_manager_id : winner_manager_id // ignore: cast_nullable_to_non_nullable
as String?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

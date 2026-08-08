// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_evaluation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeEvaluation {

 String get trade_id; String get season_id;@NumIntNullableConverter() int? get week; String get manager_id; String get display_name;@NumIntConverter() int get players_received;@NumDoubleNullableConverter() double? get points_received;
/// Create a copy of TradeEvaluation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeEvaluationCopyWith<TradeEvaluation> get copyWith => _$TradeEvaluationCopyWithImpl<TradeEvaluation>(this as TradeEvaluation, _$identity);

  /// Serializes this TradeEvaluation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeEvaluation&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.players_received, players_received) || other.players_received == players_received)&&(identical(other.points_received, points_received) || other.points_received == points_received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,week,manager_id,display_name,players_received,points_received);

@override
String toString() {
  return 'TradeEvaluation(trade_id: $trade_id, season_id: $season_id, week: $week, manager_id: $manager_id, display_name: $display_name, players_received: $players_received, points_received: $points_received)';
}


}

/// @nodoc
abstract mixin class $TradeEvaluationCopyWith<$Res>  {
  factory $TradeEvaluationCopyWith(TradeEvaluation value, $Res Function(TradeEvaluation) _then) = _$TradeEvaluationCopyWithImpl;
@useResult
$Res call({
 String trade_id, String season_id,@NumIntNullableConverter() int? week, String manager_id, String display_name,@NumIntConverter() int players_received,@NumDoubleNullableConverter() double? points_received
});




}
/// @nodoc
class _$TradeEvaluationCopyWithImpl<$Res>
    implements $TradeEvaluationCopyWith<$Res> {
  _$TradeEvaluationCopyWithImpl(this._self, this._then);

  final TradeEvaluation _self;
  final $Res Function(TradeEvaluation) _then;

/// Create a copy of TradeEvaluation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trade_id = null,Object? season_id = null,Object? week = freezed,Object? manager_id = null,Object? display_name = null,Object? players_received = null,Object? points_received = freezed,}) {
  return _then(_self.copyWith(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int?,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,players_received: null == players_received ? _self.players_received : players_received // ignore: cast_nullable_to_non_nullable
as int,points_received: freezed == points_received ? _self.points_received : points_received // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeEvaluation].
extension TradeEvaluationPatterns on TradeEvaluation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeEvaluation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeEvaluation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeEvaluation value)  $default,){
final _that = this;
switch (_that) {
case _TradeEvaluation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeEvaluation value)?  $default,){
final _that = this;
switch (_that) {
case _TradeEvaluation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trade_id,  String season_id, @NumIntNullableConverter()  int? week,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @NumDoubleNullableConverter()  double? points_received)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeEvaluation() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.week,_that.manager_id,_that.display_name,_that.players_received,_that.points_received);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trade_id,  String season_id, @NumIntNullableConverter()  int? week,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @NumDoubleNullableConverter()  double? points_received)  $default,) {final _that = this;
switch (_that) {
case _TradeEvaluation():
return $default(_that.trade_id,_that.season_id,_that.week,_that.manager_id,_that.display_name,_that.players_received,_that.points_received);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trade_id,  String season_id, @NumIntNullableConverter()  int? week,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @NumDoubleNullableConverter()  double? points_received)?  $default,) {final _that = this;
switch (_that) {
case _TradeEvaluation() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.week,_that.manager_id,_that.display_name,_that.players_received,_that.points_received);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeEvaluation implements TradeEvaluation {
  const _TradeEvaluation({required this.trade_id, required this.season_id, @NumIntNullableConverter() this.week, required this.manager_id, required this.display_name, @NumIntConverter() required this.players_received, @NumDoubleNullableConverter() this.points_received});
  factory _TradeEvaluation.fromJson(Map<String, dynamic> json) => _$TradeEvaluationFromJson(json);

@override final  String trade_id;
@override final  String season_id;
@override@NumIntNullableConverter() final  int? week;
@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int players_received;
@override@NumDoubleNullableConverter() final  double? points_received;

/// Create a copy of TradeEvaluation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeEvaluationCopyWith<_TradeEvaluation> get copyWith => __$TradeEvaluationCopyWithImpl<_TradeEvaluation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeEvaluationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeEvaluation&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.week, week) || other.week == week)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.players_received, players_received) || other.players_received == players_received)&&(identical(other.points_received, points_received) || other.points_received == points_received));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,week,manager_id,display_name,players_received,points_received);

@override
String toString() {
  return 'TradeEvaluation(trade_id: $trade_id, season_id: $season_id, week: $week, manager_id: $manager_id, display_name: $display_name, players_received: $players_received, points_received: $points_received)';
}


}

/// @nodoc
abstract mixin class _$TradeEvaluationCopyWith<$Res> implements $TradeEvaluationCopyWith<$Res> {
  factory _$TradeEvaluationCopyWith(_TradeEvaluation value, $Res Function(_TradeEvaluation) _then) = __$TradeEvaluationCopyWithImpl;
@override @useResult
$Res call({
 String trade_id, String season_id,@NumIntNullableConverter() int? week, String manager_id, String display_name,@NumIntConverter() int players_received,@NumDoubleNullableConverter() double? points_received
});




}
/// @nodoc
class __$TradeEvaluationCopyWithImpl<$Res>
    implements _$TradeEvaluationCopyWith<$Res> {
  __$TradeEvaluationCopyWithImpl(this._self, this._then);

  final _TradeEvaluation _self;
  final $Res Function(_TradeEvaluation) _then;

/// Create a copy of TradeEvaluation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trade_id = null,Object? season_id = null,Object? week = freezed,Object? manager_id = null,Object? display_name = null,Object? players_received = null,Object? points_received = freezed,}) {
  return _then(_TradeEvaluation(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,week: freezed == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as int?,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,players_received: null == players_received ? _self.players_received : players_received // ignore: cast_nullable_to_non_nullable
as int,points_received: freezed == points_received ? _self.points_received : points_received // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

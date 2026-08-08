// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeItem {

 String get id; String get trade_id; String get from_manager_id; String get to_manager_id; String get player_id;@NumDoubleNullableConverter() double? get points_after;
/// Create a copy of TradeItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeItemCopyWith<TradeItem> get copyWith => _$TradeItemCopyWithImpl<TradeItem>(this as TradeItem, _$identity);

  /// Serializes this TradeItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeItem&&(identical(other.id, id) || other.id == id)&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.from_manager_id, from_manager_id) || other.from_manager_id == from_manager_id)&&(identical(other.to_manager_id, to_manager_id) || other.to_manager_id == to_manager_id)&&(identical(other.player_id, player_id) || other.player_id == player_id)&&(identical(other.points_after, points_after) || other.points_after == points_after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trade_id,from_manager_id,to_manager_id,player_id,points_after);

@override
String toString() {
  return 'TradeItem(id: $id, trade_id: $trade_id, from_manager_id: $from_manager_id, to_manager_id: $to_manager_id, player_id: $player_id, points_after: $points_after)';
}


}

/// @nodoc
abstract mixin class $TradeItemCopyWith<$Res>  {
  factory $TradeItemCopyWith(TradeItem value, $Res Function(TradeItem) _then) = _$TradeItemCopyWithImpl;
@useResult
$Res call({
 String id, String trade_id, String from_manager_id, String to_manager_id, String player_id,@NumDoubleNullableConverter() double? points_after
});




}
/// @nodoc
class _$TradeItemCopyWithImpl<$Res>
    implements $TradeItemCopyWith<$Res> {
  _$TradeItemCopyWithImpl(this._self, this._then);

  final TradeItem _self;
  final $Res Function(TradeItem) _then;

/// Create a copy of TradeItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? trade_id = null,Object? from_manager_id = null,Object? to_manager_id = null,Object? player_id = null,Object? points_after = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,from_manager_id: null == from_manager_id ? _self.from_manager_id : from_manager_id // ignore: cast_nullable_to_non_nullable
as String,to_manager_id: null == to_manager_id ? _self.to_manager_id : to_manager_id // ignore: cast_nullable_to_non_nullable
as String,player_id: null == player_id ? _self.player_id : player_id // ignore: cast_nullable_to_non_nullable
as String,points_after: freezed == points_after ? _self.points_after : points_after // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeItem].
extension TradeItemPatterns on TradeItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeItem value)  $default,){
final _that = this;
switch (_that) {
case _TradeItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeItem value)?  $default,){
final _that = this;
switch (_that) {
case _TradeItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String trade_id,  String from_manager_id,  String to_manager_id,  String player_id, @NumDoubleNullableConverter()  double? points_after)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeItem() when $default != null:
return $default(_that.id,_that.trade_id,_that.from_manager_id,_that.to_manager_id,_that.player_id,_that.points_after);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String trade_id,  String from_manager_id,  String to_manager_id,  String player_id, @NumDoubleNullableConverter()  double? points_after)  $default,) {final _that = this;
switch (_that) {
case _TradeItem():
return $default(_that.id,_that.trade_id,_that.from_manager_id,_that.to_manager_id,_that.player_id,_that.points_after);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String trade_id,  String from_manager_id,  String to_manager_id,  String player_id, @NumDoubleNullableConverter()  double? points_after)?  $default,) {final _that = this;
switch (_that) {
case _TradeItem() when $default != null:
return $default(_that.id,_that.trade_id,_that.from_manager_id,_that.to_manager_id,_that.player_id,_that.points_after);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeItem implements TradeItem {
  const _TradeItem({required this.id, required this.trade_id, required this.from_manager_id, required this.to_manager_id, required this.player_id, @NumDoubleNullableConverter() this.points_after});
  factory _TradeItem.fromJson(Map<String, dynamic> json) => _$TradeItemFromJson(json);

@override final  String id;
@override final  String trade_id;
@override final  String from_manager_id;
@override final  String to_manager_id;
@override final  String player_id;
@override@NumDoubleNullableConverter() final  double? points_after;

/// Create a copy of TradeItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeItemCopyWith<_TradeItem> get copyWith => __$TradeItemCopyWithImpl<_TradeItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeItem&&(identical(other.id, id) || other.id == id)&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.from_manager_id, from_manager_id) || other.from_manager_id == from_manager_id)&&(identical(other.to_manager_id, to_manager_id) || other.to_manager_id == to_manager_id)&&(identical(other.player_id, player_id) || other.player_id == player_id)&&(identical(other.points_after, points_after) || other.points_after == points_after));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,trade_id,from_manager_id,to_manager_id,player_id,points_after);

@override
String toString() {
  return 'TradeItem(id: $id, trade_id: $trade_id, from_manager_id: $from_manager_id, to_manager_id: $to_manager_id, player_id: $player_id, points_after: $points_after)';
}


}

/// @nodoc
abstract mixin class _$TradeItemCopyWith<$Res> implements $TradeItemCopyWith<$Res> {
  factory _$TradeItemCopyWith(_TradeItem value, $Res Function(_TradeItem) _then) = __$TradeItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String trade_id, String from_manager_id, String to_manager_id, String player_id,@NumDoubleNullableConverter() double? points_after
});




}
/// @nodoc
class __$TradeItemCopyWithImpl<$Res>
    implements _$TradeItemCopyWith<$Res> {
  __$TradeItemCopyWithImpl(this._self, this._then);

  final _TradeItem _self;
  final $Res Function(_TradeItem) _then;

/// Create a copy of TradeItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? trade_id = null,Object? from_manager_id = null,Object? to_manager_id = null,Object? player_id = null,Object? points_after = freezed,}) {
  return _then(_TradeItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,from_manager_id: null == from_manager_id ? _self.from_manager_id : from_manager_id // ignore: cast_nullable_to_non_nullable
as String,to_manager_id: null == to_manager_id ? _self.to_manager_id : to_manager_id // ignore: cast_nullable_to_non_nullable
as String,player_id: null == player_id ? _self.player_id : player_id // ignore: cast_nullable_to_non_nullable
as String,points_after: freezed == points_after ? _self.points_after : points_after // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

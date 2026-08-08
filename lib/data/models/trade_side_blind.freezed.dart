// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trade_side_blind.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TradeSideBlind {

 String get trade_id; String get season_id; String get manager_id; String get display_name;@NumIntConverter() int get players_received;@JsonKey(fromJson: tradeSideBlindPlayersFromJson) List<Map<String, dynamic>> get players;
/// Create a copy of TradeSideBlind
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TradeSideBlindCopyWith<TradeSideBlind> get copyWith => _$TradeSideBlindCopyWithImpl<TradeSideBlind>(this as TradeSideBlind, _$identity);

  /// Serializes this TradeSideBlind to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TradeSideBlind&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.players_received, players_received) || other.players_received == players_received)&&const DeepCollectionEquality().equals(other.players, players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,manager_id,display_name,players_received,const DeepCollectionEquality().hash(players));

@override
String toString() {
  return 'TradeSideBlind(trade_id: $trade_id, season_id: $season_id, manager_id: $manager_id, display_name: $display_name, players_received: $players_received, players: $players)';
}


}

/// @nodoc
abstract mixin class $TradeSideBlindCopyWith<$Res>  {
  factory $TradeSideBlindCopyWith(TradeSideBlind value, $Res Function(TradeSideBlind) _then) = _$TradeSideBlindCopyWithImpl;
@useResult
$Res call({
 String trade_id, String season_id, String manager_id, String display_name,@NumIntConverter() int players_received,@JsonKey(fromJson: tradeSideBlindPlayersFromJson) List<Map<String, dynamic>> players
});




}
/// @nodoc
class _$TradeSideBlindCopyWithImpl<$Res>
    implements $TradeSideBlindCopyWith<$Res> {
  _$TradeSideBlindCopyWithImpl(this._self, this._then);

  final TradeSideBlind _self;
  final $Res Function(TradeSideBlind) _then;

/// Create a copy of TradeSideBlind
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trade_id = null,Object? season_id = null,Object? manager_id = null,Object? display_name = null,Object? players_received = null,Object? players = null,}) {
  return _then(_self.copyWith(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,players_received: null == players_received ? _self.players_received : players_received // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [TradeSideBlind].
extension TradeSideBlindPatterns on TradeSideBlind {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TradeSideBlind value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TradeSideBlind() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TradeSideBlind value)  $default,){
final _that = this;
switch (_that) {
case _TradeSideBlind():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TradeSideBlind value)?  $default,){
final _that = this;
switch (_that) {
case _TradeSideBlind() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trade_id,  String season_id,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @JsonKey(fromJson: tradeSideBlindPlayersFromJson)  List<Map<String, dynamic>> players)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TradeSideBlind() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.manager_id,_that.display_name,_that.players_received,_that.players);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trade_id,  String season_id,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @JsonKey(fromJson: tradeSideBlindPlayersFromJson)  List<Map<String, dynamic>> players)  $default,) {final _that = this;
switch (_that) {
case _TradeSideBlind():
return $default(_that.trade_id,_that.season_id,_that.manager_id,_that.display_name,_that.players_received,_that.players);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trade_id,  String season_id,  String manager_id,  String display_name, @NumIntConverter()  int players_received, @JsonKey(fromJson: tradeSideBlindPlayersFromJson)  List<Map<String, dynamic>> players)?  $default,) {final _that = this;
switch (_that) {
case _TradeSideBlind() when $default != null:
return $default(_that.trade_id,_that.season_id,_that.manager_id,_that.display_name,_that.players_received,_that.players);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TradeSideBlind implements TradeSideBlind {
  const _TradeSideBlind({required this.trade_id, required this.season_id, required this.manager_id, required this.display_name, @NumIntConverter() required this.players_received, @JsonKey(fromJson: tradeSideBlindPlayersFromJson) required final  List<Map<String, dynamic>> players}): _players = players;
  factory _TradeSideBlind.fromJson(Map<String, dynamic> json) => _$TradeSideBlindFromJson(json);

@override final  String trade_id;
@override final  String season_id;
@override final  String manager_id;
@override final  String display_name;
@override@NumIntConverter() final  int players_received;
 final  List<Map<String, dynamic>> _players;
@override@JsonKey(fromJson: tradeSideBlindPlayersFromJson) List<Map<String, dynamic>> get players {
  if (_players is EqualUnmodifiableListView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_players);
}


/// Create a copy of TradeSideBlind
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TradeSideBlindCopyWith<_TradeSideBlind> get copyWith => __$TradeSideBlindCopyWithImpl<_TradeSideBlind>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TradeSideBlindToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TradeSideBlind&&(identical(other.trade_id, trade_id) || other.trade_id == trade_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.players_received, players_received) || other.players_received == players_received)&&const DeepCollectionEquality().equals(other._players, _players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,trade_id,season_id,manager_id,display_name,players_received,const DeepCollectionEquality().hash(_players));

@override
String toString() {
  return 'TradeSideBlind(trade_id: $trade_id, season_id: $season_id, manager_id: $manager_id, display_name: $display_name, players_received: $players_received, players: $players)';
}


}

/// @nodoc
abstract mixin class _$TradeSideBlindCopyWith<$Res> implements $TradeSideBlindCopyWith<$Res> {
  factory _$TradeSideBlindCopyWith(_TradeSideBlind value, $Res Function(_TradeSideBlind) _then) = __$TradeSideBlindCopyWithImpl;
@override @useResult
$Res call({
 String trade_id, String season_id, String manager_id, String display_name,@NumIntConverter() int players_received,@JsonKey(fromJson: tradeSideBlindPlayersFromJson) List<Map<String, dynamic>> players
});




}
/// @nodoc
class __$TradeSideBlindCopyWithImpl<$Res>
    implements _$TradeSideBlindCopyWith<$Res> {
  __$TradeSideBlindCopyWithImpl(this._self, this._then);

  final _TradeSideBlind _self;
  final $Res Function(_TradeSideBlind) _then;

/// Create a copy of TradeSideBlind
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trade_id = null,Object? season_id = null,Object? manager_id = null,Object? display_name = null,Object? players_received = null,Object? players = null,}) {
  return _then(_TradeSideBlind(
trade_id: null == trade_id ? _self.trade_id : trade_id // ignore: cast_nullable_to_non_nullable
as String,season_id: null == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,players_received: null == players_received ? _self.players_received : players_received // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}

// dart format on

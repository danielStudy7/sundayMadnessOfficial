// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rivalry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Rivalry {

 String get manager_a; String get manager_b;@NumIntConverter() int get total_games;@NumIntConverter() int get balance;
/// Create a copy of Rivalry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RivalryCopyWith<Rivalry> get copyWith => _$RivalryCopyWithImpl<Rivalry>(this as Rivalry, _$identity);

  /// Serializes this Rivalry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rivalry&&(identical(other.manager_a, manager_a) || other.manager_a == manager_a)&&(identical(other.manager_b, manager_b) || other.manager_b == manager_b)&&(identical(other.total_games, total_games) || other.total_games == total_games)&&(identical(other.balance, balance) || other.balance == balance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_a,manager_b,total_games,balance);

@override
String toString() {
  return 'Rivalry(manager_a: $manager_a, manager_b: $manager_b, total_games: $total_games, balance: $balance)';
}


}

/// @nodoc
abstract mixin class $RivalryCopyWith<$Res>  {
  factory $RivalryCopyWith(Rivalry value, $Res Function(Rivalry) _then) = _$RivalryCopyWithImpl;
@useResult
$Res call({
 String manager_a, String manager_b,@NumIntConverter() int total_games,@NumIntConverter() int balance
});




}
/// @nodoc
class _$RivalryCopyWithImpl<$Res>
    implements $RivalryCopyWith<$Res> {
  _$RivalryCopyWithImpl(this._self, this._then);

  final Rivalry _self;
  final $Res Function(Rivalry) _then;

/// Create a copy of Rivalry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_a = null,Object? manager_b = null,Object? total_games = null,Object? balance = null,}) {
  return _then(_self.copyWith(
manager_a: null == manager_a ? _self.manager_a : manager_a // ignore: cast_nullable_to_non_nullable
as String,manager_b: null == manager_b ? _self.manager_b : manager_b // ignore: cast_nullable_to_non_nullable
as String,total_games: null == total_games ? _self.total_games : total_games // ignore: cast_nullable_to_non_nullable
as int,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Rivalry].
extension RivalryPatterns on Rivalry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rivalry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rivalry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rivalry value)  $default,){
final _that = this;
switch (_that) {
case _Rivalry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rivalry value)?  $default,){
final _that = this;
switch (_that) {
case _Rivalry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_a,  String manager_b, @NumIntConverter()  int total_games, @NumIntConverter()  int balance)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rivalry() when $default != null:
return $default(_that.manager_a,_that.manager_b,_that.total_games,_that.balance);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_a,  String manager_b, @NumIntConverter()  int total_games, @NumIntConverter()  int balance)  $default,) {final _that = this;
switch (_that) {
case _Rivalry():
return $default(_that.manager_a,_that.manager_b,_that.total_games,_that.balance);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_a,  String manager_b, @NumIntConverter()  int total_games, @NumIntConverter()  int balance)?  $default,) {final _that = this;
switch (_that) {
case _Rivalry() when $default != null:
return $default(_that.manager_a,_that.manager_b,_that.total_games,_that.balance);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Rivalry implements Rivalry {
  const _Rivalry({required this.manager_a, required this.manager_b, @NumIntConverter() required this.total_games, @NumIntConverter() required this.balance});
  factory _Rivalry.fromJson(Map<String, dynamic> json) => _$RivalryFromJson(json);

@override final  String manager_a;
@override final  String manager_b;
@override@NumIntConverter() final  int total_games;
@override@NumIntConverter() final  int balance;

/// Create a copy of Rivalry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RivalryCopyWith<_Rivalry> get copyWith => __$RivalryCopyWithImpl<_Rivalry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RivalryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rivalry&&(identical(other.manager_a, manager_a) || other.manager_a == manager_a)&&(identical(other.manager_b, manager_b) || other.manager_b == manager_b)&&(identical(other.total_games, total_games) || other.total_games == total_games)&&(identical(other.balance, balance) || other.balance == balance));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_a,manager_b,total_games,balance);

@override
String toString() {
  return 'Rivalry(manager_a: $manager_a, manager_b: $manager_b, total_games: $total_games, balance: $balance)';
}


}

/// @nodoc
abstract mixin class _$RivalryCopyWith<$Res> implements $RivalryCopyWith<$Res> {
  factory _$RivalryCopyWith(_Rivalry value, $Res Function(_Rivalry) _then) = __$RivalryCopyWithImpl;
@override @useResult
$Res call({
 String manager_a, String manager_b,@NumIntConverter() int total_games,@NumIntConverter() int balance
});




}
/// @nodoc
class __$RivalryCopyWithImpl<$Res>
    implements _$RivalryCopyWith<$Res> {
  __$RivalryCopyWithImpl(this._self, this._then);

  final _Rivalry _self;
  final $Res Function(_Rivalry) _then;

/// Create a copy of Rivalry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_a = null,Object? manager_b = null,Object? total_games = null,Object? balance = null,}) {
  return _then(_Rivalry(
manager_a: null == manager_a ? _self.manager_a : manager_a // ignore: cast_nullable_to_non_nullable
as String,manager_b: null == manager_b ? _self.manager_b : manager_b // ignore: cast_nullable_to_non_nullable
as String,total_games: null == total_games ? _self.total_games : total_games // ignore: cast_nullable_to_non_nullable
as int,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

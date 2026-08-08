// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'luck_index.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LuckIndex {

 String get manager_id; String get display_name;@NumDoubleNullableConverter() double? get actual_win_pct;@NumDoubleNullableConverter() double? get expected_win_pct;@NumDoubleNullableConverter() double? get luck;
/// Create a copy of LuckIndex
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LuckIndexCopyWith<LuckIndex> get copyWith => _$LuckIndexCopyWithImpl<LuckIndex>(this as LuckIndex, _$identity);

  /// Serializes this LuckIndex to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LuckIndex&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.actual_win_pct, actual_win_pct) || other.actual_win_pct == actual_win_pct)&&(identical(other.expected_win_pct, expected_win_pct) || other.expected_win_pct == expected_win_pct)&&(identical(other.luck, luck) || other.luck == luck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,actual_win_pct,expected_win_pct,luck);

@override
String toString() {
  return 'LuckIndex(manager_id: $manager_id, display_name: $display_name, actual_win_pct: $actual_win_pct, expected_win_pct: $expected_win_pct, luck: $luck)';
}


}

/// @nodoc
abstract mixin class $LuckIndexCopyWith<$Res>  {
  factory $LuckIndexCopyWith(LuckIndex value, $Res Function(LuckIndex) _then) = _$LuckIndexCopyWithImpl;
@useResult
$Res call({
 String manager_id, String display_name,@NumDoubleNullableConverter() double? actual_win_pct,@NumDoubleNullableConverter() double? expected_win_pct,@NumDoubleNullableConverter() double? luck
});




}
/// @nodoc
class _$LuckIndexCopyWithImpl<$Res>
    implements $LuckIndexCopyWith<$Res> {
  _$LuckIndexCopyWithImpl(this._self, this._then);

  final LuckIndex _self;
  final $Res Function(LuckIndex) _then;

/// Create a copy of LuckIndex
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? manager_id = null,Object? display_name = null,Object? actual_win_pct = freezed,Object? expected_win_pct = freezed,Object? luck = freezed,}) {
  return _then(_self.copyWith(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,actual_win_pct: freezed == actual_win_pct ? _self.actual_win_pct : actual_win_pct // ignore: cast_nullable_to_non_nullable
as double?,expected_win_pct: freezed == expected_win_pct ? _self.expected_win_pct : expected_win_pct // ignore: cast_nullable_to_non_nullable
as double?,luck: freezed == luck ? _self.luck : luck // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [LuckIndex].
extension LuckIndexPatterns on LuckIndex {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LuckIndex value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LuckIndex() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LuckIndex value)  $default,){
final _that = this;
switch (_that) {
case _LuckIndex():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LuckIndex value)?  $default,){
final _that = this;
switch (_that) {
case _LuckIndex() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumDoubleNullableConverter()  double? actual_win_pct, @NumDoubleNullableConverter()  double? expected_win_pct, @NumDoubleNullableConverter()  double? luck)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LuckIndex() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.actual_win_pct,_that.expected_win_pct,_that.luck);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String manager_id,  String display_name, @NumDoubleNullableConverter()  double? actual_win_pct, @NumDoubleNullableConverter()  double? expected_win_pct, @NumDoubleNullableConverter()  double? luck)  $default,) {final _that = this;
switch (_that) {
case _LuckIndex():
return $default(_that.manager_id,_that.display_name,_that.actual_win_pct,_that.expected_win_pct,_that.luck);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String manager_id,  String display_name, @NumDoubleNullableConverter()  double? actual_win_pct, @NumDoubleNullableConverter()  double? expected_win_pct, @NumDoubleNullableConverter()  double? luck)?  $default,) {final _that = this;
switch (_that) {
case _LuckIndex() when $default != null:
return $default(_that.manager_id,_that.display_name,_that.actual_win_pct,_that.expected_win_pct,_that.luck);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LuckIndex implements LuckIndex {
  const _LuckIndex({required this.manager_id, required this.display_name, @NumDoubleNullableConverter() this.actual_win_pct, @NumDoubleNullableConverter() this.expected_win_pct, @NumDoubleNullableConverter() this.luck});
  factory _LuckIndex.fromJson(Map<String, dynamic> json) => _$LuckIndexFromJson(json);

@override final  String manager_id;
@override final  String display_name;
@override@NumDoubleNullableConverter() final  double? actual_win_pct;
@override@NumDoubleNullableConverter() final  double? expected_win_pct;
@override@NumDoubleNullableConverter() final  double? luck;

/// Create a copy of LuckIndex
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LuckIndexCopyWith<_LuckIndex> get copyWith => __$LuckIndexCopyWithImpl<_LuckIndex>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LuckIndexToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LuckIndex&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.actual_win_pct, actual_win_pct) || other.actual_win_pct == actual_win_pct)&&(identical(other.expected_win_pct, expected_win_pct) || other.expected_win_pct == expected_win_pct)&&(identical(other.luck, luck) || other.luck == luck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,manager_id,display_name,actual_win_pct,expected_win_pct,luck);

@override
String toString() {
  return 'LuckIndex(manager_id: $manager_id, display_name: $display_name, actual_win_pct: $actual_win_pct, expected_win_pct: $expected_win_pct, luck: $luck)';
}


}

/// @nodoc
abstract mixin class _$LuckIndexCopyWith<$Res> implements $LuckIndexCopyWith<$Res> {
  factory _$LuckIndexCopyWith(_LuckIndex value, $Res Function(_LuckIndex) _then) = __$LuckIndexCopyWithImpl;
@override @useResult
$Res call({
 String manager_id, String display_name,@NumDoubleNullableConverter() double? actual_win_pct,@NumDoubleNullableConverter() double? expected_win_pct,@NumDoubleNullableConverter() double? luck
});




}
/// @nodoc
class __$LuckIndexCopyWithImpl<$Res>
    implements _$LuckIndexCopyWith<$Res> {
  __$LuckIndexCopyWithImpl(this._self, this._then);

  final _LuckIndex _self;
  final $Res Function(_LuckIndex) _then;

/// Create a copy of LuckIndex
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? manager_id = null,Object? display_name = null,Object? actual_win_pct = freezed,Object? expected_win_pct = freezed,Object? luck = freezed,}) {
  return _then(_LuckIndex(
manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,actual_win_pct: freezed == actual_win_pct ? _self.actual_win_pct : actual_win_pct // ignore: cast_nullable_to_non_nullable
as double?,expected_win_pct: freezed == expected_win_pct ? _self.expected_win_pct : expected_win_pct // ignore: cast_nullable_to_non_nullable
as double?,luck: freezed == luck ? _self.luck : luck // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manager_achievement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ManagerAchievement {

 String get id; String get manager_id; String get achievement_id; String? get season_id; DateTime? get earned_at; Map<String, dynamic>? get meta;
/// Create a copy of ManagerAchievement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagerAchievementCopyWith<ManagerAchievement> get copyWith => _$ManagerAchievementCopyWithImpl<ManagerAchievement>(this as ManagerAchievement, _$identity);

  /// Serializes this ManagerAchievement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagerAchievement&&(identical(other.id, id) || other.id == id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.achievement_id, achievement_id) || other.achievement_id == achievement_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.earned_at, earned_at) || other.earned_at == earned_at)&&const DeepCollectionEquality().equals(other.meta, meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,manager_id,achievement_id,season_id,earned_at,const DeepCollectionEquality().hash(meta));

@override
String toString() {
  return 'ManagerAchievement(id: $id, manager_id: $manager_id, achievement_id: $achievement_id, season_id: $season_id, earned_at: $earned_at, meta: $meta)';
}


}

/// @nodoc
abstract mixin class $ManagerAchievementCopyWith<$Res>  {
  factory $ManagerAchievementCopyWith(ManagerAchievement value, $Res Function(ManagerAchievement) _then) = _$ManagerAchievementCopyWithImpl;
@useResult
$Res call({
 String id, String manager_id, String achievement_id, String? season_id, DateTime? earned_at, Map<String, dynamic>? meta
});




}
/// @nodoc
class _$ManagerAchievementCopyWithImpl<$Res>
    implements $ManagerAchievementCopyWith<$Res> {
  _$ManagerAchievementCopyWithImpl(this._self, this._then);

  final ManagerAchievement _self;
  final $Res Function(ManagerAchievement) _then;

/// Create a copy of ManagerAchievement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? manager_id = null,Object? achievement_id = null,Object? season_id = freezed,Object? earned_at = freezed,Object? meta = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,achievement_id: null == achievement_id ? _self.achievement_id : achievement_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,earned_at: freezed == earned_at ? _self.earned_at : earned_at // ignore: cast_nullable_to_non_nullable
as DateTime?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ManagerAchievement].
extension ManagerAchievementPatterns on ManagerAchievement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagerAchievement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagerAchievement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagerAchievement value)  $default,){
final _that = this;
switch (_that) {
case _ManagerAchievement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagerAchievement value)?  $default,){
final _that = this;
switch (_that) {
case _ManagerAchievement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String manager_id,  String achievement_id,  String? season_id,  DateTime? earned_at,  Map<String, dynamic>? meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagerAchievement() when $default != null:
return $default(_that.id,_that.manager_id,_that.achievement_id,_that.season_id,_that.earned_at,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String manager_id,  String achievement_id,  String? season_id,  DateTime? earned_at,  Map<String, dynamic>? meta)  $default,) {final _that = this;
switch (_that) {
case _ManagerAchievement():
return $default(_that.id,_that.manager_id,_that.achievement_id,_that.season_id,_that.earned_at,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String manager_id,  String achievement_id,  String? season_id,  DateTime? earned_at,  Map<String, dynamic>? meta)?  $default,) {final _that = this;
switch (_that) {
case _ManagerAchievement() when $default != null:
return $default(_that.id,_that.manager_id,_that.achievement_id,_that.season_id,_that.earned_at,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManagerAchievement implements ManagerAchievement {
  const _ManagerAchievement({required this.id, required this.manager_id, required this.achievement_id, this.season_id, this.earned_at, final  Map<String, dynamic>? meta}): _meta = meta;
  factory _ManagerAchievement.fromJson(Map<String, dynamic> json) => _$ManagerAchievementFromJson(json);

@override final  String id;
@override final  String manager_id;
@override final  String achievement_id;
@override final  String? season_id;
@override final  DateTime? earned_at;
 final  Map<String, dynamic>? _meta;
@override Map<String, dynamic>? get meta {
  final value = _meta;
  if (value == null) return null;
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of ManagerAchievement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagerAchievementCopyWith<_ManagerAchievement> get copyWith => __$ManagerAchievementCopyWithImpl<_ManagerAchievement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManagerAchievementToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagerAchievement&&(identical(other.id, id) || other.id == id)&&(identical(other.manager_id, manager_id) || other.manager_id == manager_id)&&(identical(other.achievement_id, achievement_id) || other.achievement_id == achievement_id)&&(identical(other.season_id, season_id) || other.season_id == season_id)&&(identical(other.earned_at, earned_at) || other.earned_at == earned_at)&&const DeepCollectionEquality().equals(other._meta, _meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,manager_id,achievement_id,season_id,earned_at,const DeepCollectionEquality().hash(_meta));

@override
String toString() {
  return 'ManagerAchievement(id: $id, manager_id: $manager_id, achievement_id: $achievement_id, season_id: $season_id, earned_at: $earned_at, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$ManagerAchievementCopyWith<$Res> implements $ManagerAchievementCopyWith<$Res> {
  factory _$ManagerAchievementCopyWith(_ManagerAchievement value, $Res Function(_ManagerAchievement) _then) = __$ManagerAchievementCopyWithImpl;
@override @useResult
$Res call({
 String id, String manager_id, String achievement_id, String? season_id, DateTime? earned_at, Map<String, dynamic>? meta
});




}
/// @nodoc
class __$ManagerAchievementCopyWithImpl<$Res>
    implements _$ManagerAchievementCopyWith<$Res> {
  __$ManagerAchievementCopyWithImpl(this._self, this._then);

  final _ManagerAchievement _self;
  final $Res Function(_ManagerAchievement) _then;

/// Create a copy of ManagerAchievement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? manager_id = null,Object? achievement_id = null,Object? season_id = freezed,Object? earned_at = freezed,Object? meta = freezed,}) {
  return _then(_ManagerAchievement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,manager_id: null == manager_id ? _self.manager_id : manager_id // ignore: cast_nullable_to_non_nullable
as String,achievement_id: null == achievement_id ? _self.achievement_id : achievement_id // ignore: cast_nullable_to_non_nullable
as String,season_id: freezed == season_id ? _self.season_id : season_id // ignore: cast_nullable_to_non_nullable
as String?,earned_at: freezed == earned_at ? _self.earned_at : earned_at // ignore: cast_nullable_to_non_nullable
as DateTime?,meta: freezed == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on

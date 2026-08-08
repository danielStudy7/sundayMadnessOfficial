// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manager.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Manager {

 String get id; String? get user_id; String get display_name; String? get full_name; String? get avatar_url;/// Legacy-Spiegel von [status] (`active` ↔ true).
 bool get is_active;/// `active` | `ausgetreten` — ausgetretene Manager bleiben in den Stats.
 String get status; DateTime? get created_at; DateTime? get updated_at;
/// Create a copy of Manager
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagerCopyWith<Manager> get copyWith => _$ManagerCopyWithImpl<Manager>(this as Manager, _$identity);

  /// Serializes this Manager to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Manager&&(identical(other.id, id) || other.id == id)&&(identical(other.user_id, user_id) || other.user_id == user_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.full_name, full_name) || other.full_name == full_name)&&(identical(other.avatar_url, avatar_url) || other.avatar_url == avatar_url)&&(identical(other.is_active, is_active) || other.is_active == is_active)&&(identical(other.status, status) || other.status == status)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,user_id,display_name,full_name,avatar_url,is_active,status,created_at,updated_at);

@override
String toString() {
  return 'Manager(id: $id, user_id: $user_id, display_name: $display_name, full_name: $full_name, avatar_url: $avatar_url, is_active: $is_active, status: $status, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class $ManagerCopyWith<$Res>  {
  factory $ManagerCopyWith(Manager value, $Res Function(Manager) _then) = _$ManagerCopyWithImpl;
@useResult
$Res call({
 String id, String? user_id, String display_name, String? full_name, String? avatar_url, bool is_active, String status, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class _$ManagerCopyWithImpl<$Res>
    implements $ManagerCopyWith<$Res> {
  _$ManagerCopyWithImpl(this._self, this._then);

  final Manager _self;
  final $Res Function(Manager) _then;

/// Create a copy of Manager
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? user_id = freezed,Object? display_name = null,Object? full_name = freezed,Object? avatar_url = freezed,Object? is_active = null,Object? status = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user_id: freezed == user_id ? _self.user_id : user_id // ignore: cast_nullable_to_non_nullable
as String?,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,full_name: freezed == full_name ? _self.full_name : full_name // ignore: cast_nullable_to_non_nullable
as String?,avatar_url: freezed == avatar_url ? _self.avatar_url : avatar_url // ignore: cast_nullable_to_non_nullable
as String?,is_active: null == is_active ? _self.is_active : is_active // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Manager].
extension ManagerPatterns on Manager {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Manager value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Manager() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Manager value)  $default,){
final _that = this;
switch (_that) {
case _Manager():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Manager value)?  $default,){
final _that = this;
switch (_that) {
case _Manager() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? user_id,  String display_name,  String? full_name,  String? avatar_url,  bool is_active,  String status,  DateTime? created_at,  DateTime? updated_at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Manager() when $default != null:
return $default(_that.id,_that.user_id,_that.display_name,_that.full_name,_that.avatar_url,_that.is_active,_that.status,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? user_id,  String display_name,  String? full_name,  String? avatar_url,  bool is_active,  String status,  DateTime? created_at,  DateTime? updated_at)  $default,) {final _that = this;
switch (_that) {
case _Manager():
return $default(_that.id,_that.user_id,_that.display_name,_that.full_name,_that.avatar_url,_that.is_active,_that.status,_that.created_at,_that.updated_at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? user_id,  String display_name,  String? full_name,  String? avatar_url,  bool is_active,  String status,  DateTime? created_at,  DateTime? updated_at)?  $default,) {final _that = this;
switch (_that) {
case _Manager() when $default != null:
return $default(_that.id,_that.user_id,_that.display_name,_that.full_name,_that.avatar_url,_that.is_active,_that.status,_that.created_at,_that.updated_at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Manager implements Manager {
  const _Manager({required this.id, this.user_id, required this.display_name, this.full_name, this.avatar_url, this.is_active = true, this.status = 'active', this.created_at, this.updated_at});
  factory _Manager.fromJson(Map<String, dynamic> json) => _$ManagerFromJson(json);

@override final  String id;
@override final  String? user_id;
@override final  String display_name;
@override final  String? full_name;
@override final  String? avatar_url;
/// Legacy-Spiegel von [status] (`active` ↔ true).
@override@JsonKey() final  bool is_active;
/// `active` | `ausgetreten` — ausgetretene Manager bleiben in den Stats.
@override@JsonKey() final  String status;
@override final  DateTime? created_at;
@override final  DateTime? updated_at;

/// Create a copy of Manager
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagerCopyWith<_Manager> get copyWith => __$ManagerCopyWithImpl<_Manager>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManagerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Manager&&(identical(other.id, id) || other.id == id)&&(identical(other.user_id, user_id) || other.user_id == user_id)&&(identical(other.display_name, display_name) || other.display_name == display_name)&&(identical(other.full_name, full_name) || other.full_name == full_name)&&(identical(other.avatar_url, avatar_url) || other.avatar_url == avatar_url)&&(identical(other.is_active, is_active) || other.is_active == is_active)&&(identical(other.status, status) || other.status == status)&&(identical(other.created_at, created_at) || other.created_at == created_at)&&(identical(other.updated_at, updated_at) || other.updated_at == updated_at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,user_id,display_name,full_name,avatar_url,is_active,status,created_at,updated_at);

@override
String toString() {
  return 'Manager(id: $id, user_id: $user_id, display_name: $display_name, full_name: $full_name, avatar_url: $avatar_url, is_active: $is_active, status: $status, created_at: $created_at, updated_at: $updated_at)';
}


}

/// @nodoc
abstract mixin class _$ManagerCopyWith<$Res> implements $ManagerCopyWith<$Res> {
  factory _$ManagerCopyWith(_Manager value, $Res Function(_Manager) _then) = __$ManagerCopyWithImpl;
@override @useResult
$Res call({
 String id, String? user_id, String display_name, String? full_name, String? avatar_url, bool is_active, String status, DateTime? created_at, DateTime? updated_at
});




}
/// @nodoc
class __$ManagerCopyWithImpl<$Res>
    implements _$ManagerCopyWith<$Res> {
  __$ManagerCopyWithImpl(this._self, this._then);

  final _Manager _self;
  final $Res Function(_Manager) _then;

/// Create a copy of Manager
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? user_id = freezed,Object? display_name = null,Object? full_name = freezed,Object? avatar_url = freezed,Object? is_active = null,Object? status = null,Object? created_at = freezed,Object? updated_at = freezed,}) {
  return _then(_Manager(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,user_id: freezed == user_id ? _self.user_id : user_id // ignore: cast_nullable_to_non_nullable
as String?,display_name: null == display_name ? _self.display_name : display_name // ignore: cast_nullable_to_non_nullable
as String,full_name: freezed == full_name ? _self.full_name : full_name // ignore: cast_nullable_to_non_nullable
as String?,avatar_url: freezed == avatar_url ? _self.avatar_url : avatar_url // ignore: cast_nullable_to_non_nullable
as String?,is_active: null == is_active ? _self.is_active : is_active // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,created_at: freezed == created_at ? _self.created_at : created_at // ignore: cast_nullable_to_non_nullable
as DateTime?,updated_at: freezed == updated_at ? _self.updated_at : updated_at // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

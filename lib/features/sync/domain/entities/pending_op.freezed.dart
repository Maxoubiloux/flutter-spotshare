// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_op.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingOp {

 String get id; PendingOpType get type;/// Id of the spot concerned.
 String get entityId;/// Author of the action: it is only sent while this user is signed in.
 String get uid;/// Content of the action, JSON values only.
 Map<String, Object?> get payload; int get attempts; String? get lastError; DateTime get createdAt;
/// Create a copy of PendingOp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingOpCopyWith<PendingOp> get copyWith => _$PendingOpCopyWithImpl<PendingOp>(this as PendingOp, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingOp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingOp&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&const DeepCollectionEquality().equals(other.payload, _this.payload)&&(identical(other.attempts, _this.attempts) || other.attempts == _this.attempts)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as PendingOp;
  return Object.hash(runtimeType,_this.id,_this.type,_this.entityId,_this.uid,const DeepCollectionEquality().hash(_this.payload),_this.attempts,_this.lastError,_this.createdAt);
}

@override
String toString() {
  final _this = this as PendingOp;
  return 'PendingOp(id: ${_this.id}, type: ${_this.type}, entityId: ${_this.entityId}, uid: ${_this.uid}, payload: ${_this.payload}, attempts: ${_this.attempts}, lastError: ${_this.lastError}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PendingOpCopyWith<$Res>  {
  factory $PendingOpCopyWith(PendingOp value, $Res Function(PendingOp) _then) = _$PendingOpCopyWithImpl;
@useResult
$Res call({
 String id, PendingOpType type, String entityId, String uid, Map<String, Object?> payload, int attempts, String? lastError, DateTime createdAt
});




}
/// @nodoc
class _$PendingOpCopyWithImpl<$Res>
    implements $PendingOpCopyWith<$Res> {
  _$PendingOpCopyWithImpl(this._self, this._then);

  final PendingOp _self;
  final $Res Function(PendingOp) _then;

/// Create a copy of PendingOp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? entityId = null,Object? uid = null,Object? payload = null,Object? attempts = null,Object? lastError = freezed,Object? createdAt = null,}) {
  return _then(PendingOp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PendingOpType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingOp].
extension PendingOpPatterns on PendingOp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingOp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingOp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingOp value)  $default,){
final _that = this;
switch (_that) {
case _PendingOp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingOp value)?  $default,){
final _that = this;
switch (_that) {
case _PendingOp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PendingOpType type,  String entityId,  String uid,  Map<String, Object?> payload,  int attempts,  String? lastError,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingOp() when $default != null:
return $default(_that.id,_that.type,_that.entityId,_that.uid,_that.payload,_that.attempts,_that.lastError,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PendingOpType type,  String entityId,  String uid,  Map<String, Object?> payload,  int attempts,  String? lastError,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PendingOp():
return $default(_that.id,_that.type,_that.entityId,_that.uid,_that.payload,_that.attempts,_that.lastError,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PendingOpType type,  String entityId,  String uid,  Map<String, Object?> payload,  int attempts,  String? lastError,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PendingOp() when $default != null:
return $default(_that.id,_that.type,_that.entityId,_that.uid,_that.payload,_that.attempts,_that.lastError,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _PendingOp extends PendingOp {
  const _PendingOp({required this.id, required this.type, required this.entityId, required this.uid, required  Map<String, Object?> payload, this.attempts = 0, this.lastError, required this.createdAt}): _payload = payload,super._();
  

@override final  String id;
@override final  PendingOpType type;
/// Id of the spot concerned.
@override final  String entityId;
/// Author of the action: it is only sent while this user is signed in.
@override final  String uid;
/// Content of the action, JSON values only.
 final  Map<String, Object?> _payload;
/// Content of the action, JSON values only.
@override Map<String, Object?> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}

@override@JsonKey() final  int attempts;
@override final  String? lastError;
@override final  DateTime createdAt;

/// Create a copy of PendingOp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingOpCopyWith<_PendingOp> get copyWith => __$PendingOpCopyWithImpl<_PendingOp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingOp&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.uid, uid) || other.uid == uid)&&const DeepCollectionEquality().equals(other.payload, _payload)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,entityId,uid,const DeepCollectionEquality().hash(_payload),attempts,lastError,createdAt);
}

@override
String toString() {
    return 'PendingOp(id: $id, type: $type, entityId: $entityId, uid: $uid, payload: $payload, attempts: $attempts, lastError: $lastError, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PendingOpCopyWith<$Res> implements $PendingOpCopyWith<$Res> {
  factory _$PendingOpCopyWith(_PendingOp value, $Res Function(_PendingOp) _then) = __$PendingOpCopyWithImpl;
@override @useResult
$Res call({
 String id, PendingOpType type, String entityId, String uid, Map<String, Object?> payload, int attempts, String? lastError, DateTime createdAt
});




}
/// @nodoc
class __$PendingOpCopyWithImpl<$Res>
    implements _$PendingOpCopyWith<$Res> {
  __$PendingOpCopyWithImpl(this._self, this._then);

  final _PendingOp _self;
  final $Res Function(_PendingOp) _then;

/// Create a copy of PendingOp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? entityId = null,Object? uid = null,Object? payload = null,Object? attempts = null,Object? lastError = freezed,Object? createdAt = null,}) {
  return _then(_PendingOp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PendingOpType,entityId: null == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

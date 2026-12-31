// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncStatus()';
}


}

/// @nodoc
class $SyncStatusCopyWith<$Res>  {
$SyncStatusCopyWith(SyncStatus _, $Res Function(SyncStatus) __);
}


/// Adds pattern-matching-related methods to [SyncStatus].
extension SyncStatusPatterns on SyncStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncIdle value)?  idle,TResult Function( SyncRunning value)?  syncing,TResult Function( SyncPending value)?  pending,TResult Function( SyncFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncRunning() when syncing != null:
return syncing(_that);case SyncPending() when pending != null:
return pending(_that);case SyncFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncIdle value)  idle,required TResult Function( SyncRunning value)  syncing,required TResult Function( SyncPending value)  pending,required TResult Function( SyncFailed value)  failed,}){
final _that = this;
switch (_that) {
case SyncIdle():
return idle(_that);case SyncRunning():
return syncing(_that);case SyncPending():
return pending(_that);case SyncFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncIdle value)?  idle,TResult? Function( SyncRunning value)?  syncing,TResult? Function( SyncPending value)?  pending,TResult? Function( SyncFailed value)?  failed,}){
final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle(_that);case SyncRunning() when syncing != null:
return syncing(_that);case SyncPending() when pending != null:
return pending(_that);case SyncFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  syncing,TResult Function( int count)?  pending,TResult Function( int count)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncRunning() when syncing != null:
return syncing();case SyncPending() when pending != null:
return pending(_that.count);case SyncFailed() when failed != null:
return failed(_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  syncing,required TResult Function( int count)  pending,required TResult Function( int count)  failed,}) {final _that = this;
switch (_that) {
case SyncIdle():
return idle();case SyncRunning():
return syncing();case SyncPending():
return pending(_that.count);case SyncFailed():
return failed(_that.count);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  syncing,TResult? Function( int count)?  pending,TResult? Function( int count)?  failed,}) {final _that = this;
switch (_that) {
case SyncIdle() when idle != null:
return idle();case SyncRunning() when syncing != null:
return syncing();case SyncPending() when pending != null:
return pending(_that.count);case SyncFailed() when failed != null:
return failed(_that.count);case _:
  return null;

}
}

}

/// @nodoc


class SyncIdle implements SyncStatus {
  const SyncIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncStatus.idle()';
}


}




/// @nodoc


class SyncRunning implements SyncStatus {
  const SyncRunning();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncRunning);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SyncStatus.syncing()';
}


}




/// @nodoc


class SyncPending implements SyncStatus {
  const SyncPending(this.count);
  

 final  int count;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncPendingCopyWith<SyncPending> get copyWith => _$SyncPendingCopyWithImpl<SyncPending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncPending&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'SyncStatus.pending(count: $count)';
}


}

/// @nodoc
abstract mixin class $SyncPendingCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncPendingCopyWith(SyncPending value, $Res Function(SyncPending) _then) = _$SyncPendingCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$SyncPendingCopyWithImpl<$Res>
    implements $SyncPendingCopyWith<$Res> {
  _$SyncPendingCopyWithImpl(this._self, this._then);

  final SyncPending _self;
  final $Res Function(SyncPending) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(SyncPending(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SyncFailed implements SyncStatus {
  const SyncFailed(this.count);
  

 final  int count;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncFailedCopyWith<SyncFailed> get copyWith => _$SyncFailedCopyWithImpl<SyncFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncFailed&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'SyncStatus.failed(count: $count)';
}


}

/// @nodoc
abstract mixin class $SyncFailedCopyWith<$Res> implements $SyncStatusCopyWith<$Res> {
  factory $SyncFailedCopyWith(SyncFailed value, $Res Function(SyncFailed) _then) = _$SyncFailedCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$SyncFailedCopyWithImpl<$Res>
    implements $SyncFailedCopyWith<$Res> {
  _$SyncFailedCopyWithImpl(this._self, this._then);

  final SyncFailed _self;
  final $Res Function(SyncFailed) _then;

/// Create a copy of SyncStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(SyncFailed(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

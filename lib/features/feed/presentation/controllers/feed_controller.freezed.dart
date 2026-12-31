// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedQuery {

 int get limit; SpotCategory? get category;
/// Create a copy of FeedQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedQueryCopyWith<FeedQuery> get copyWith => _$FeedQueryCopyWithImpl<FeedQuery>(this as FeedQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedQuery&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.category, _this.category) || other.category == _this.category));
}


@override
int get hashCode {
  final _this = this as FeedQuery;
  return Object.hash(runtimeType,_this.limit,_this.category);
}

@override
String toString() {
  final _this = this as FeedQuery;
  return 'FeedQuery(limit: ${_this.limit}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $FeedQueryCopyWith<$Res>  {
  factory $FeedQueryCopyWith(FeedQuery value, $Res Function(FeedQuery) _then) = _$FeedQueryCopyWithImpl;
@useResult
$Res call({
 int limit, SpotCategory? category
});




}
/// @nodoc
class _$FeedQueryCopyWithImpl<$Res>
    implements $FeedQueryCopyWith<$Res> {
  _$FeedQueryCopyWithImpl(this._self, this._then);

  final FeedQuery _self;
  final $Res Function(FeedQuery) _then;

/// Create a copy of FeedQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? category = freezed,}) {
  return _then(FeedQuery(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedQuery].
extension FeedQueryPatterns on FeedQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedQuery value)  $default,){
final _that = this;
switch (_that) {
case _FeedQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedQuery value)?  $default,){
final _that = this;
switch (_that) {
case _FeedQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  SpotCategory? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedQuery() when $default != null:
return $default(_that.limit,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  SpotCategory? category)  $default,) {final _that = this;
switch (_that) {
case _FeedQuery():
return $default(_that.limit,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  SpotCategory? category)?  $default,) {final _that = this;
switch (_that) {
case _FeedQuery() when $default != null:
return $default(_that.limit,_that.category);case _:
  return null;

}
}

}

/// @nodoc


class _FeedQuery implements FeedQuery {
  const _FeedQuery({this.limit = FeedController.pageSize, this.category});
  

@override@JsonKey() final  int limit;
@override final  SpotCategory? category;

/// Create a copy of FeedQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedQueryCopyWith<_FeedQuery> get copyWith => __$FeedQueryCopyWithImpl<_FeedQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedQuery&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,limit,category);
}

@override
String toString() {
    return 'FeedQuery(limit: $limit, category: $category)';
}


}

/// @nodoc
abstract mixin class _$FeedQueryCopyWith<$Res> implements $FeedQueryCopyWith<$Res> {
  factory _$FeedQueryCopyWith(_FeedQuery value, $Res Function(_FeedQuery) _then) = __$FeedQueryCopyWithImpl;
@override @useResult
$Res call({
 int limit, SpotCategory? category
});




}
/// @nodoc
class __$FeedQueryCopyWithImpl<$Res>
    implements _$FeedQueryCopyWith<$Res> {
  __$FeedQueryCopyWithImpl(this._self, this._then);

  final _FeedQuery _self;
  final $Res Function(_FeedQuery) _then;

/// Create a copy of FeedQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? category = freezed,}) {
  return _then(_FeedQuery(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory?,
  ));
}


}

// dart format on

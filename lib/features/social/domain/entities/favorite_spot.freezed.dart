// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favorite_spot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FavoriteSpot {

 String get spotId; String get title; String? get thumbUrl; DateTime get createdAt;
/// Create a copy of FavoriteSpot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteSpotCopyWith<FavoriteSpot> get copyWith => _$FavoriteSpotCopyWithImpl<FavoriteSpot>(this as FavoriteSpot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FavoriteSpot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteSpot&&(identical(other.spotId, _this.spotId) || other.spotId == _this.spotId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as FavoriteSpot;
  return Object.hash(runtimeType,_this.spotId,_this.title,_this.thumbUrl,_this.createdAt);
}

@override
String toString() {
  final _this = this as FavoriteSpot;
  return 'FavoriteSpot(spotId: ${_this.spotId}, title: ${_this.title}, thumbUrl: ${_this.thumbUrl}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $FavoriteSpotCopyWith<$Res>  {
  factory $FavoriteSpotCopyWith(FavoriteSpot value, $Res Function(FavoriteSpot) _then) = _$FavoriteSpotCopyWithImpl;
@useResult
$Res call({
 String spotId, String title, String? thumbUrl, DateTime createdAt
});




}
/// @nodoc
class _$FavoriteSpotCopyWithImpl<$Res>
    implements $FavoriteSpotCopyWith<$Res> {
  _$FavoriteSpotCopyWithImpl(this._self, this._then);

  final FavoriteSpot _self;
  final $Res Function(FavoriteSpot) _then;

/// Create a copy of FavoriteSpot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? spotId = null,Object? title = null,Object? thumbUrl = freezed,Object? createdAt = null,}) {
  return _then(FavoriteSpot(
spotId: null == spotId ? _self.spotId : spotId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FavoriteSpot].
extension FavoriteSpotPatterns on FavoriteSpot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteSpot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteSpot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteSpot value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteSpot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteSpot value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteSpot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String spotId,  String title,  String? thumbUrl,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteSpot() when $default != null:
return $default(_that.spotId,_that.title,_that.thumbUrl,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String spotId,  String title,  String? thumbUrl,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _FavoriteSpot():
return $default(_that.spotId,_that.title,_that.thumbUrl,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String spotId,  String title,  String? thumbUrl,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteSpot() when $default != null:
return $default(_that.spotId,_that.title,_that.thumbUrl,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _FavoriteSpot implements FavoriteSpot {
  const _FavoriteSpot({required this.spotId, required this.title, this.thumbUrl, required this.createdAt});
  

@override final  String spotId;
@override final  String title;
@override final  String? thumbUrl;
@override final  DateTime createdAt;

/// Create a copy of FavoriteSpot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteSpotCopyWith<_FavoriteSpot> get copyWith => __$FavoriteSpotCopyWithImpl<_FavoriteSpot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteSpot&&(identical(other.spotId, spotId) || other.spotId == spotId)&&(identical(other.title, title) || other.title == title)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,spotId,title,thumbUrl,createdAt);
}

@override
String toString() {
    return 'FavoriteSpot(spotId: $spotId, title: $title, thumbUrl: $thumbUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteSpotCopyWith<$Res> implements $FavoriteSpotCopyWith<$Res> {
  factory _$FavoriteSpotCopyWith(_FavoriteSpot value, $Res Function(_FavoriteSpot) _then) = __$FavoriteSpotCopyWithImpl;
@override @useResult
$Res call({
 String spotId, String title, String? thumbUrl, DateTime createdAt
});




}
/// @nodoc
class __$FavoriteSpotCopyWithImpl<$Res>
    implements _$FavoriteSpotCopyWith<$Res> {
  __$FavoriteSpotCopyWithImpl(this._self, this._then);

  final _FavoriteSpot _self;
  final $Res Function(_FavoriteSpot) _then;

/// Create a copy of FavoriteSpot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? spotId = null,Object? title = null,Object? thumbUrl = freezed,Object? createdAt = null,}) {
  return _then(_FavoriteSpot(
spotId: null == spotId ? _self.spotId : spotId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'local_photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LocalPhoto {

 String get path; int get width; int get height;
/// Create a copy of LocalPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocalPhotoCopyWith<LocalPhoto> get copyWith => _$LocalPhotoCopyWithImpl<LocalPhoto>(this as LocalPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LocalPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocalPhoto&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height));
}


@override
int get hashCode {
  final _this = this as LocalPhoto;
  return Object.hash(runtimeType,_this.path,_this.width,_this.height);
}

@override
String toString() {
  final _this = this as LocalPhoto;
  return 'LocalPhoto(path: ${_this.path}, width: ${_this.width}, height: ${_this.height})';
}


}

/// @nodoc
abstract mixin class $LocalPhotoCopyWith<$Res>  {
  factory $LocalPhotoCopyWith(LocalPhoto value, $Res Function(LocalPhoto) _then) = _$LocalPhotoCopyWithImpl;
@useResult
$Res call({
 String path, int width, int height
});




}
/// @nodoc
class _$LocalPhotoCopyWithImpl<$Res>
    implements $LocalPhotoCopyWith<$Res> {
  _$LocalPhotoCopyWithImpl(this._self, this._then);

  final LocalPhoto _self;
  final $Res Function(LocalPhoto) _then;

/// Create a copy of LocalPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? width = null,Object? height = null,}) {
  return _then(LocalPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LocalPhoto].
extension LocalPhotoPatterns on LocalPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LocalPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocalPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LocalPhoto value)  $default,){
final _that = this;
switch (_that) {
case _LocalPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LocalPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _LocalPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  int width,  int height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocalPhoto() when $default != null:
return $default(_that.path,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  int width,  int height)  $default,) {final _that = this;
switch (_that) {
case _LocalPhoto():
return $default(_that.path,_that.width,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  int width,  int height)?  $default,) {final _that = this;
switch (_that) {
case _LocalPhoto() when $default != null:
return $default(_that.path,_that.width,_that.height);case _:
  return null;

}
}

}

/// @nodoc


class _LocalPhoto implements LocalPhoto {
  const _LocalPhoto({required this.path, required this.width, required this.height});
  

@override final  String path;
@override final  int width;
@override final  int height;

/// Create a copy of LocalPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocalPhotoCopyWith<_LocalPhoto> get copyWith => __$LocalPhotoCopyWithImpl<_LocalPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocalPhoto&&(identical(other.path, path) || other.path == path)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path,width,height);
}

@override
String toString() {
    return 'LocalPhoto(path: $path, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class _$LocalPhotoCopyWith<$Res> implements $LocalPhotoCopyWith<$Res> {
  factory _$LocalPhotoCopyWith(_LocalPhoto value, $Res Function(_LocalPhoto) _then) = __$LocalPhotoCopyWithImpl;
@override @useResult
$Res call({
 String path, int width, int height
});




}
/// @nodoc
class __$LocalPhotoCopyWithImpl<$Res>
    implements _$LocalPhotoCopyWith<$Res> {
  __$LocalPhotoCopyWithImpl(this._self, this._then);

  final _LocalPhoto _self;
  final $Res Function(_LocalPhoto) _then;

/// Create a copy of LocalPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? width = null,Object? height = null,}) {
  return _then(_LocalPhoto(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

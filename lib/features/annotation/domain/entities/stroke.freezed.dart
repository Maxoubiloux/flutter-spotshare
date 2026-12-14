// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stroke.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StrokePoint {

 double get x; double get y;
/// Create a copy of StrokePoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StrokePointCopyWith<StrokePoint> get copyWith => _$StrokePointCopyWithImpl<StrokePoint>(this as StrokePoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StrokePoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StrokePoint&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y));
}


@override
int get hashCode {
  final _this = this as StrokePoint;
  return Object.hash(runtimeType,_this.x,_this.y);
}

@override
String toString() {
  final _this = this as StrokePoint;
  return 'StrokePoint(x: ${_this.x}, y: ${_this.y})';
}


}

/// @nodoc
abstract mixin class $StrokePointCopyWith<$Res>  {
  factory $StrokePointCopyWith(StrokePoint value, $Res Function(StrokePoint) _then) = _$StrokePointCopyWithImpl;
@useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class _$StrokePointCopyWithImpl<$Res>
    implements $StrokePointCopyWith<$Res> {
  _$StrokePointCopyWithImpl(this._self, this._then);

  final StrokePoint _self;
  final $Res Function(StrokePoint) _then;

/// Create a copy of StrokePoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,}) {
  return _then(StrokePoint(
null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [StrokePoint].
extension StrokePointPatterns on StrokePoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StrokePoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StrokePoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StrokePoint value)  $default,){
final _that = this;
switch (_that) {
case _StrokePoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StrokePoint value)?  $default,){
final _that = this;
switch (_that) {
case _StrokePoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StrokePoint() when $default != null:
return $default(_that.x,_that.y);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y)  $default,) {final _that = this;
switch (_that) {
case _StrokePoint():
return $default(_that.x,_that.y);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y)?  $default,) {final _that = this;
switch (_that) {
case _StrokePoint() when $default != null:
return $default(_that.x,_that.y);case _:
  return null;

}
}

}

/// @nodoc


class _StrokePoint implements StrokePoint {
  const _StrokePoint(this.x, this.y);
  

@override final  double x;
@override final  double y;

/// Create a copy of StrokePoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StrokePointCopyWith<_StrokePoint> get copyWith => __$StrokePointCopyWithImpl<_StrokePoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StrokePoint&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y));
}


@override
int get hashCode {
    return Object.hash(runtimeType,x,y);
}

@override
String toString() {
    return 'StrokePoint(x: $x, y: $y)';
}


}

/// @nodoc
abstract mixin class _$StrokePointCopyWith<$Res> implements $StrokePointCopyWith<$Res> {
  factory _$StrokePointCopyWith(_StrokePoint value, $Res Function(_StrokePoint) _then) = __$StrokePointCopyWithImpl;
@override @useResult
$Res call({
 double x, double y
});




}
/// @nodoc
class __$StrokePointCopyWithImpl<$Res>
    implements _$StrokePointCopyWith<$Res> {
  __$StrokePointCopyWithImpl(this._self, this._then);

  final _StrokePoint _self;
  final $Res Function(_StrokePoint) _then;

/// Create a copy of StrokePoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,}) {
  return _then(_StrokePoint(
null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$Stroke {

 List<StrokePoint> get points;/// ARGB colour as an int (e.g. `0xFFE53935`): Flutter's `Color` is not
/// allowed in the domain.
 int get colorValue;/// Width in logical pixels of the editor.
 double get width;
/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StrokeCopyWith<Stroke> get copyWith => _$StrokeCopyWithImpl<Stroke>(this as Stroke, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Stroke;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stroke&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.colorValue, _this.colorValue) || other.colorValue == _this.colorValue)&&(identical(other.width, _this.width) || other.width == _this.width));
}


@override
int get hashCode {
  final _this = this as Stroke;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.points),_this.colorValue,_this.width);
}

@override
String toString() {
  final _this = this as Stroke;
  return 'Stroke(points: ${_this.points}, colorValue: ${_this.colorValue}, width: ${_this.width})';
}


}

/// @nodoc
abstract mixin class $StrokeCopyWith<$Res>  {
  factory $StrokeCopyWith(Stroke value, $Res Function(Stroke) _then) = _$StrokeCopyWithImpl;
@useResult
$Res call({
 List<StrokePoint> points, int colorValue, double width
});




}
/// @nodoc
class _$StrokeCopyWithImpl<$Res>
    implements $StrokeCopyWith<$Res> {
  _$StrokeCopyWithImpl(this._self, this._then);

  final Stroke _self;
  final $Res Function(Stroke) _then;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? points = null,Object? colorValue = null,Object? width = null,}) {
  return _then(Stroke(
points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<StrokePoint>,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Stroke].
extension StrokePatterns on Stroke {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stroke value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stroke() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stroke value)  $default,){
final _that = this;
switch (_that) {
case _Stroke():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stroke value)?  $default,){
final _that = this;
switch (_that) {
case _Stroke() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<StrokePoint> points,  int colorValue,  double width)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that.points,_that.colorValue,_that.width);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<StrokePoint> points,  int colorValue,  double width)  $default,) {final _that = this;
switch (_that) {
case _Stroke():
return $default(_that.points,_that.colorValue,_that.width);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<StrokePoint> points,  int colorValue,  double width)?  $default,) {final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that.points,_that.colorValue,_that.width);case _:
  return null;

}
}

}

/// @nodoc


class _Stroke implements Stroke {
  const _Stroke({required  List<StrokePoint> points, required this.colorValue, required this.width}): _points = points;
  

 final  List<StrokePoint> _points;
@override List<StrokePoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

/// ARGB colour as an int (e.g. `0xFFE53935`): Flutter's `Color` is not
/// allowed in the domain.
@override final  int colorValue;
/// Width in logical pixels of the editor.
@override final  double width;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StrokeCopyWith<_Stroke> get copyWith => __$StrokeCopyWithImpl<_Stroke>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stroke&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.colorValue, colorValue) || other.colorValue == colorValue)&&(identical(other.width, width) || other.width == width));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_points),colorValue,width);
}

@override
String toString() {
    return 'Stroke(points: $points, colorValue: $colorValue, width: $width)';
}


}

/// @nodoc
abstract mixin class _$StrokeCopyWith<$Res> implements $StrokeCopyWith<$Res> {
  factory _$StrokeCopyWith(_Stroke value, $Res Function(_Stroke) _then) = __$StrokeCopyWithImpl;
@override @useResult
$Res call({
 List<StrokePoint> points, int colorValue, double width
});




}
/// @nodoc
class __$StrokeCopyWithImpl<$Res>
    implements _$StrokeCopyWith<$Res> {
  __$StrokeCopyWithImpl(this._self, this._then);

  final _Stroke _self;
  final $Res Function(_Stroke) _then;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? points = null,Object? colorValue = null,Object? width = null,}) {
  return _then(_Stroke(
points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<StrokePoint>,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapFilter {

 double get radiusKm; SpotCategory? get category;/// Searched area; `null` = around the user.
 GeoPosition? get center;
/// Create a copy of MapFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapFilterCopyWith<MapFilter> get copyWith => _$MapFilterCopyWithImpl<MapFilter>(this as MapFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MapFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapFilter&&(identical(other.radiusKm, _this.radiusKm) || other.radiusKm == _this.radiusKm)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.center, _this.center) || other.center == _this.center));
}


@override
int get hashCode {
  final _this = this as MapFilter;
  return Object.hash(runtimeType,_this.radiusKm,_this.category,_this.center);
}

@override
String toString() {
  final _this = this as MapFilter;
  return 'MapFilter(radiusKm: ${_this.radiusKm}, category: ${_this.category}, center: ${_this.center})';
}


}

/// @nodoc
abstract mixin class $MapFilterCopyWith<$Res>  {
  factory $MapFilterCopyWith(MapFilter value, $Res Function(MapFilter) _then) = _$MapFilterCopyWithImpl;
@useResult
$Res call({
 double radiusKm, SpotCategory? category, GeoPosition? center
});




}
/// @nodoc
class _$MapFilterCopyWithImpl<$Res>
    implements $MapFilterCopyWith<$Res> {
  _$MapFilterCopyWithImpl(this._self, this._then);

  final MapFilter _self;
  final $Res Function(MapFilter) _then;

/// Create a copy of MapFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? radiusKm = null,Object? category = freezed,Object? center = freezed,}) {
  return _then(MapFilter(
radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory?,center: freezed == center ? _self.center : center // ignore: cast_nullable_to_non_nullable
as GeoPosition?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapFilter].
extension MapFilterPatterns on MapFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapFilter value)  $default,){
final _that = this;
switch (_that) {
case _MapFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapFilter value)?  $default,){
final _that = this;
switch (_that) {
case _MapFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double radiusKm,  SpotCategory? category,  GeoPosition? center)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapFilter() when $default != null:
return $default(_that.radiusKm,_that.category,_that.center);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double radiusKm,  SpotCategory? category,  GeoPosition? center)  $default,) {final _that = this;
switch (_that) {
case _MapFilter():
return $default(_that.radiusKm,_that.category,_that.center);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double radiusKm,  SpotCategory? category,  GeoPosition? center)?  $default,) {final _that = this;
switch (_that) {
case _MapFilter() when $default != null:
return $default(_that.radiusKm,_that.category,_that.center);case _:
  return null;

}
}

}

/// @nodoc


class _MapFilter implements MapFilter {
  const _MapFilter({this.radiusKm = 5, this.category, this.center});
  

@override@JsonKey() final  double radiusKm;
@override final  SpotCategory? category;
/// Searched area; `null` = around the user.
@override final  GeoPosition? center;

/// Create a copy of MapFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapFilterCopyWith<_MapFilter> get copyWith => __$MapFilterCopyWithImpl<_MapFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapFilter&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.category, category) || other.category == category)&&(identical(other.center, center) || other.center == center));
}


@override
int get hashCode {
    return Object.hash(runtimeType,radiusKm,category,center);
}

@override
String toString() {
    return 'MapFilter(radiusKm: $radiusKm, category: $category, center: $center)';
}


}

/// @nodoc
abstract mixin class _$MapFilterCopyWith<$Res> implements $MapFilterCopyWith<$Res> {
  factory _$MapFilterCopyWith(_MapFilter value, $Res Function(_MapFilter) _then) = __$MapFilterCopyWithImpl;
@override @useResult
$Res call({
 double radiusKm, SpotCategory? category, GeoPosition? center
});




}
/// @nodoc
class __$MapFilterCopyWithImpl<$Res>
    implements _$MapFilterCopyWith<$Res> {
  __$MapFilterCopyWithImpl(this._self, this._then);

  final _MapFilter _self;
  final $Res Function(_MapFilter) _then;

/// Create a copy of MapFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? radiusKm = null,Object? category = freezed,Object? center = freezed,}) {
  return _then(_MapFilter(
radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory?,center: freezed == center ? _self.center : center // ignore: cast_nullable_to_non_nullable
as GeoPosition?,
  ));
}


}

// dart format on

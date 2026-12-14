// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'annotation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AnnotationState {

/// Finished strokes, oldest first.
 List<Stroke> get strokes;/// Strokes removed by undo, the most recent last (popped by redo).
 List<Stroke> get redoStack;/// Stroke being drawn (finger still on the screen), `null` otherwise.
 Stroke? get current;/// Colour and width of the next stroke.
 int get colorValue; double get width;
/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AnnotationStateCopyWith<AnnotationState> get copyWith => _$AnnotationStateCopyWithImpl<AnnotationState>(this as AnnotationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AnnotationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AnnotationState&&const DeepCollectionEquality().equals(other.strokes, _this.strokes)&&const DeepCollectionEquality().equals(other.redoStack, _this.redoStack)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.colorValue, _this.colorValue) || other.colorValue == _this.colorValue)&&(identical(other.width, _this.width) || other.width == _this.width));
}


@override
int get hashCode {
  final _this = this as AnnotationState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.strokes),const DeepCollectionEquality().hash(_this.redoStack),_this.current,_this.colorValue,_this.width);
}

@override
String toString() {
  final _this = this as AnnotationState;
  return 'AnnotationState(strokes: ${_this.strokes}, redoStack: ${_this.redoStack}, current: ${_this.current}, colorValue: ${_this.colorValue}, width: ${_this.width})';
}


}

/// @nodoc
abstract mixin class $AnnotationStateCopyWith<$Res>  {
  factory $AnnotationStateCopyWith(AnnotationState value, $Res Function(AnnotationState) _then) = _$AnnotationStateCopyWithImpl;
@useResult
$Res call({
 List<Stroke> strokes, List<Stroke> redoStack, Stroke? current, int colorValue, double width
});


$StrokeCopyWith<$Res>? get current;

}
/// @nodoc
class _$AnnotationStateCopyWithImpl<$Res>
    implements $AnnotationStateCopyWith<$Res> {
  _$AnnotationStateCopyWithImpl(this._self, this._then);

  final AnnotationState _self;
  final $Res Function(AnnotationState) _then;

/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? strokes = null,Object? redoStack = null,Object? current = freezed,Object? colorValue = null,Object? width = null,}) {
  return _then(AnnotationState(
strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<Stroke>,redoStack: null == redoStack ? _self.redoStack : redoStack // ignore: cast_nullable_to_non_nullable
as List<Stroke>,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as Stroke?,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StrokeCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $StrokeCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}


/// Adds pattern-matching-related methods to [AnnotationState].
extension AnnotationStatePatterns on AnnotationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AnnotationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AnnotationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AnnotationState value)  $default,){
final _that = this;
switch (_that) {
case _AnnotationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AnnotationState value)?  $default,){
final _that = this;
switch (_that) {
case _AnnotationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Stroke> strokes,  List<Stroke> redoStack,  Stroke? current,  int colorValue,  double width)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AnnotationState() when $default != null:
return $default(_that.strokes,_that.redoStack,_that.current,_that.colorValue,_that.width);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Stroke> strokes,  List<Stroke> redoStack,  Stroke? current,  int colorValue,  double width)  $default,) {final _that = this;
switch (_that) {
case _AnnotationState():
return $default(_that.strokes,_that.redoStack,_that.current,_that.colorValue,_that.width);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Stroke> strokes,  List<Stroke> redoStack,  Stroke? current,  int colorValue,  double width)?  $default,) {final _that = this;
switch (_that) {
case _AnnotationState() when $default != null:
return $default(_that.strokes,_that.redoStack,_that.current,_that.colorValue,_that.width);case _:
  return null;

}
}

}

/// @nodoc


class _AnnotationState extends AnnotationState {
  const _AnnotationState({ List<Stroke> strokes = const <Stroke>[],  List<Stroke> redoStack = const <Stroke>[], this.current, this.colorValue = 0xFFE53935, this.width = 6}): _strokes = strokes,_redoStack = redoStack,super._();
  

/// Finished strokes, oldest first.
 final  List<Stroke> _strokes;
/// Finished strokes, oldest first.
@override@JsonKey() List<Stroke> get strokes {
  if (_strokes is EqualUnmodifiableListView) return _strokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strokes);
}

/// Strokes removed by undo, the most recent last (popped by redo).
 final  List<Stroke> _redoStack;
/// Strokes removed by undo, the most recent last (popped by redo).
@override@JsonKey() List<Stroke> get redoStack {
  if (_redoStack is EqualUnmodifiableListView) return _redoStack;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redoStack);
}

/// Stroke being drawn (finger still on the screen), `null` otherwise.
@override final  Stroke? current;
/// Colour and width of the next stroke.
@override@JsonKey() final  int colorValue;
@override@JsonKey() final  double width;

/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AnnotationStateCopyWith<_AnnotationState> get copyWith => __$AnnotationStateCopyWithImpl<_AnnotationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AnnotationState&&const DeepCollectionEquality().equals(other.strokes, _strokes)&&const DeepCollectionEquality().equals(other.redoStack, _redoStack)&&(identical(other.current, current) || other.current == current)&&(identical(other.colorValue, colorValue) || other.colorValue == colorValue)&&(identical(other.width, width) || other.width == width));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_strokes),const DeepCollectionEquality().hash(_redoStack),current,colorValue,width);
}

@override
String toString() {
    return 'AnnotationState(strokes: $strokes, redoStack: $redoStack, current: $current, colorValue: $colorValue, width: $width)';
}


}

/// @nodoc
abstract mixin class _$AnnotationStateCopyWith<$Res> implements $AnnotationStateCopyWith<$Res> {
  factory _$AnnotationStateCopyWith(_AnnotationState value, $Res Function(_AnnotationState) _then) = __$AnnotationStateCopyWithImpl;
@override @useResult
$Res call({
 List<Stroke> strokes, List<Stroke> redoStack, Stroke? current, int colorValue, double width
});


@override $StrokeCopyWith<$Res>? get current;

}
/// @nodoc
class __$AnnotationStateCopyWithImpl<$Res>
    implements _$AnnotationStateCopyWith<$Res> {
  __$AnnotationStateCopyWithImpl(this._self, this._then);

  final _AnnotationState _self;
  final $Res Function(_AnnotationState) _then;

/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? strokes = null,Object? redoStack = null,Object? current = freezed,Object? colorValue = null,Object? width = null,}) {
  return _then(_AnnotationState(
strokes: null == strokes ? _self._strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<Stroke>,redoStack: null == redoStack ? _self._redoStack : redoStack // ignore: cast_nullable_to_non_nullable
as List<Stroke>,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as Stroke?,colorValue: null == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of AnnotationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StrokeCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $StrokeCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}

// dart format on

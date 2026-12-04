// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'spot_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SpotDraft {

/// `null` = creation; non-null = edition of an existing spot.
 String? get id; String get title; String get description; SpotCategory get category; List<String> get tags; String get address; double? get lat; double? get lng;/// New photos (local files) to upload.
 List<String> get localPhotoPaths;/// Photos already online (edition).
 List<String> get photoUrls;
/// Create a copy of SpotDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpotDraftCopyWith<SpotDraft> get copyWith => _$SpotDraftCopyWithImpl<SpotDraft>(this as SpotDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SpotDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpotDraft&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&const DeepCollectionEquality().equals(other.localPhotoPaths, _this.localPhotoPaths)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls));
}


@override
int get hashCode {
  final _this = this as SpotDraft;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.category,const DeepCollectionEquality().hash(_this.tags),_this.address,_this.lat,_this.lng,const DeepCollectionEquality().hash(_this.localPhotoPaths),const DeepCollectionEquality().hash(_this.photoUrls));
}

@override
String toString() {
  final _this = this as SpotDraft;
  return 'SpotDraft(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, category: ${_this.category}, tags: ${_this.tags}, address: ${_this.address}, lat: ${_this.lat}, lng: ${_this.lng}, localPhotoPaths: ${_this.localPhotoPaths}, photoUrls: ${_this.photoUrls})';
}


}

/// @nodoc
abstract mixin class $SpotDraftCopyWith<$Res>  {
  factory $SpotDraftCopyWith(SpotDraft value, $Res Function(SpotDraft) _then) = _$SpotDraftCopyWithImpl;
@useResult
$Res call({
 String? id, String title, String description, SpotCategory category, List<String> tags, String address, double? lat, double? lng, List<String> localPhotoPaths, List<String> photoUrls
});




}
/// @nodoc
class _$SpotDraftCopyWithImpl<$Res>
    implements $SpotDraftCopyWith<$Res> {
  _$SpotDraftCopyWithImpl(this._self, this._then);

  final SpotDraft _self;
  final $Res Function(SpotDraft) _then;

/// Create a copy of SpotDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? description = null,Object? category = null,Object? tags = null,Object? address = null,Object? lat = freezed,Object? lng = freezed,Object? localPhotoPaths = null,Object? photoUrls = null,}) {
  return _then(SpotDraft(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,localPhotoPaths: null == localPhotoPaths ? _self.localPhotoPaths : localPhotoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SpotDraft].
extension SpotDraftPatterns on SpotDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpotDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpotDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpotDraft value)  $default,){
final _that = this;
switch (_that) {
case _SpotDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpotDraft value)?  $default,){
final _that = this;
switch (_that) {
case _SpotDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String title,  String description,  SpotCategory category,  List<String> tags,  String address,  double? lat,  double? lng,  List<String> localPhotoPaths,  List<String> photoUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpotDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.address,_that.lat,_that.lng,_that.localPhotoPaths,_that.photoUrls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String title,  String description,  SpotCategory category,  List<String> tags,  String address,  double? lat,  double? lng,  List<String> localPhotoPaths,  List<String> photoUrls)  $default,) {final _that = this;
switch (_that) {
case _SpotDraft():
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.address,_that.lat,_that.lng,_that.localPhotoPaths,_that.photoUrls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String title,  String description,  SpotCategory category,  List<String> tags,  String address,  double? lat,  double? lng,  List<String> localPhotoPaths,  List<String> photoUrls)?  $default,) {final _that = this;
switch (_that) {
case _SpotDraft() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.tags,_that.address,_that.lat,_that.lng,_that.localPhotoPaths,_that.photoUrls);case _:
  return null;

}
}

}

/// @nodoc


class _SpotDraft implements SpotDraft {
  const _SpotDraft({this.id, this.title = '', this.description = '', this.category = SpotCategory.other,  List<String> tags = const <String>[], this.address = '', this.lat, this.lng,  List<String> localPhotoPaths = const <String>[],  List<String> photoUrls = const <String>[]}): _tags = tags,_localPhotoPaths = localPhotoPaths,_photoUrls = photoUrls;
  

/// `null` = creation; non-null = edition of an existing spot.
@override final  String? id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override@JsonKey() final  SpotCategory category;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  String address;
@override final  double? lat;
@override final  double? lng;
/// New photos (local files) to upload.
 final  List<String> _localPhotoPaths;
/// New photos (local files) to upload.
@override@JsonKey() List<String> get localPhotoPaths {
  if (_localPhotoPaths is EqualUnmodifiableListView) return _localPhotoPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_localPhotoPaths);
}

/// Photos already online (edition).
 final  List<String> _photoUrls;
/// Photos already online (edition).
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}


/// Create a copy of SpotDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpotDraftCopyWith<_SpotDraft> get copyWith => __$SpotDraftCopyWithImpl<_SpotDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpotDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.address, address) || other.address == address)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&const DeepCollectionEquality().equals(other.localPhotoPaths, _localPhotoPaths)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,category,const DeepCollectionEquality().hash(_tags),address,lat,lng,const DeepCollectionEquality().hash(_localPhotoPaths),const DeepCollectionEquality().hash(_photoUrls));
}

@override
String toString() {
    return 'SpotDraft(id: $id, title: $title, description: $description, category: $category, tags: $tags, address: $address, lat: $lat, lng: $lng, localPhotoPaths: $localPhotoPaths, photoUrls: $photoUrls)';
}


}

/// @nodoc
abstract mixin class _$SpotDraftCopyWith<$Res> implements $SpotDraftCopyWith<$Res> {
  factory _$SpotDraftCopyWith(_SpotDraft value, $Res Function(_SpotDraft) _then) = __$SpotDraftCopyWithImpl;
@override @useResult
$Res call({
 String? id, String title, String description, SpotCategory category, List<String> tags, String address, double? lat, double? lng, List<String> localPhotoPaths, List<String> photoUrls
});




}
/// @nodoc
class __$SpotDraftCopyWithImpl<$Res>
    implements _$SpotDraftCopyWith<$Res> {
  __$SpotDraftCopyWithImpl(this._self, this._then);

  final _SpotDraft _self;
  final $Res Function(_SpotDraft) _then;

/// Create a copy of SpotDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? description = null,Object? category = null,Object? tags = null,Object? address = null,Object? lat = freezed,Object? lng = freezed,Object? localPhotoPaths = null,Object? photoUrls = null,}) {
  return _then(_SpotDraft(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,localPhotoPaths: null == localPhotoPaths ? _self._localPhotoPaths : localPhotoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on

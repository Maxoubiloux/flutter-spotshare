// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'spot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Spot {

 String get id; String get authorId; String get authorName; String get title; String get description; SpotCategory get category; double get lat; double get lng; String get address; List<String> get tags; List<String> get photoUrls;/// Photos captured offline, not uploaded yet.
 List<String> get localPhotoPaths; String? get thumbUrl;/// Optional short video played in the feed.
 String? get videoUrl; double get ratingAvg; int get ratingCount; int get likesCount; int get commentsCount; DateTime get createdAt; DateTime? get updatedAt;/// Created or edited offline, not yet on the server.
 bool get isPendingSync;
/// Create a copy of Spot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpotCopyWith<Spot> get copyWith => _$SpotCopyWithImpl<Spot>(this as Spot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Spot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Spot&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.address, _this.address) || other.address == _this.address)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&const DeepCollectionEquality().equals(other.localPhotoPaths, _this.localPhotoPaths)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.videoUrl, _this.videoUrl) || other.videoUrl == _this.videoUrl)&&(identical(other.ratingAvg, _this.ratingAvg) || other.ratingAvg == _this.ratingAvg)&&(identical(other.ratingCount, _this.ratingCount) || other.ratingCount == _this.ratingCount)&&(identical(other.likesCount, _this.likesCount) || other.likesCount == _this.likesCount)&&(identical(other.commentsCount, _this.commentsCount) || other.commentsCount == _this.commentsCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isPendingSync, _this.isPendingSync) || other.isPendingSync == _this.isPendingSync));
}


@override
int get hashCode {
  final _this = this as Spot;
  return Object.hashAll([runtimeType,_this.id,_this.authorId,_this.authorName,_this.title,_this.description,_this.category,_this.lat,_this.lng,_this.address,const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.photoUrls),const DeepCollectionEquality().hash(_this.localPhotoPaths),_this.thumbUrl,_this.videoUrl,_this.ratingAvg,_this.ratingCount,_this.likesCount,_this.commentsCount,_this.createdAt,_this.updatedAt,_this.isPendingSync]);
}

@override
String toString() {
  final _this = this as Spot;
  return 'Spot(id: ${_this.id}, authorId: ${_this.authorId}, authorName: ${_this.authorName}, title: ${_this.title}, description: ${_this.description}, category: ${_this.category}, lat: ${_this.lat}, lng: ${_this.lng}, address: ${_this.address}, tags: ${_this.tags}, photoUrls: ${_this.photoUrls}, localPhotoPaths: ${_this.localPhotoPaths}, thumbUrl: ${_this.thumbUrl}, videoUrl: ${_this.videoUrl}, ratingAvg: ${_this.ratingAvg}, ratingCount: ${_this.ratingCount}, likesCount: ${_this.likesCount}, commentsCount: ${_this.commentsCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isPendingSync: ${_this.isPendingSync})';
}


}

/// @nodoc
abstract mixin class $SpotCopyWith<$Res>  {
  factory $SpotCopyWith(Spot value, $Res Function(Spot) _then) = _$SpotCopyWithImpl;
@useResult
$Res call({
 String id, String authorId, String authorName, String title, String description, SpotCategory category, double lat, double lng, String address, List<String> tags, List<String> photoUrls, List<String> localPhotoPaths, String? thumbUrl, String? videoUrl, double ratingAvg, int ratingCount, int likesCount, int commentsCount, DateTime createdAt, DateTime? updatedAt, bool isPendingSync
});




}
/// @nodoc
class _$SpotCopyWithImpl<$Res>
    implements $SpotCopyWith<$Res> {
  _$SpotCopyWithImpl(this._self, this._then);

  final Spot _self;
  final $Res Function(Spot) _then;

/// Create a copy of Spot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? authorId = null,Object? authorName = null,Object? title = null,Object? description = null,Object? category = null,Object? lat = null,Object? lng = null,Object? address = null,Object? tags = null,Object? photoUrls = null,Object? localPhotoPaths = null,Object? thumbUrl = freezed,Object? videoUrl = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? likesCount = null,Object? commentsCount = null,Object? createdAt = null,Object? updatedAt = freezed,Object? isPendingSync = null,}) {
  return _then(Spot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,localPhotoPaths: null == localPhotoPaths ? _self.localPhotoPaths : localPhotoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,likesCount: null == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isPendingSync: null == isPendingSync ? _self.isPendingSync : isPendingSync // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Spot].
extension SpotPatterns on Spot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Spot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Spot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Spot value)  $default,){
final _that = this;
switch (_that) {
case _Spot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Spot value)?  $default,){
final _that = this;
switch (_that) {
case _Spot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String authorId,  String authorName,  String title,  String description,  SpotCategory category,  double lat,  double lng,  String address,  List<String> tags,  List<String> photoUrls,  List<String> localPhotoPaths,  String? thumbUrl,  String? videoUrl,  double ratingAvg,  int ratingCount,  int likesCount,  int commentsCount,  DateTime createdAt,  DateTime? updatedAt,  bool isPendingSync)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Spot() when $default != null:
return $default(_that.id,_that.authorId,_that.authorName,_that.title,_that.description,_that.category,_that.lat,_that.lng,_that.address,_that.tags,_that.photoUrls,_that.localPhotoPaths,_that.thumbUrl,_that.videoUrl,_that.ratingAvg,_that.ratingCount,_that.likesCount,_that.commentsCount,_that.createdAt,_that.updatedAt,_that.isPendingSync);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String authorId,  String authorName,  String title,  String description,  SpotCategory category,  double lat,  double lng,  String address,  List<String> tags,  List<String> photoUrls,  List<String> localPhotoPaths,  String? thumbUrl,  String? videoUrl,  double ratingAvg,  int ratingCount,  int likesCount,  int commentsCount,  DateTime createdAt,  DateTime? updatedAt,  bool isPendingSync)  $default,) {final _that = this;
switch (_that) {
case _Spot():
return $default(_that.id,_that.authorId,_that.authorName,_that.title,_that.description,_that.category,_that.lat,_that.lng,_that.address,_that.tags,_that.photoUrls,_that.localPhotoPaths,_that.thumbUrl,_that.videoUrl,_that.ratingAvg,_that.ratingCount,_that.likesCount,_that.commentsCount,_that.createdAt,_that.updatedAt,_that.isPendingSync);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String authorId,  String authorName,  String title,  String description,  SpotCategory category,  double lat,  double lng,  String address,  List<String> tags,  List<String> photoUrls,  List<String> localPhotoPaths,  String? thumbUrl,  String? videoUrl,  double ratingAvg,  int ratingCount,  int likesCount,  int commentsCount,  DateTime createdAt,  DateTime? updatedAt,  bool isPendingSync)?  $default,) {final _that = this;
switch (_that) {
case _Spot() when $default != null:
return $default(_that.id,_that.authorId,_that.authorName,_that.title,_that.description,_that.category,_that.lat,_that.lng,_that.address,_that.tags,_that.photoUrls,_that.localPhotoPaths,_that.thumbUrl,_that.videoUrl,_that.ratingAvg,_that.ratingCount,_that.likesCount,_that.commentsCount,_that.createdAt,_that.updatedAt,_that.isPendingSync);case _:
  return null;

}
}

}

/// @nodoc


class _Spot extends Spot {
  const _Spot({required this.id, required this.authorId, required this.authorName, required this.title, required this.description, required this.category, required this.lat, required this.lng, required this.address,  List<String> tags = const <String>[],  List<String> photoUrls = const <String>[],  List<String> localPhotoPaths = const <String>[], this.thumbUrl, this.videoUrl, this.ratingAvg = 0, this.ratingCount = 0, this.likesCount = 0, this.commentsCount = 0, required this.createdAt, this.updatedAt, this.isPendingSync = false}): _tags = tags,_photoUrls = photoUrls,_localPhotoPaths = localPhotoPaths,super._();
  

@override final  String id;
@override final  String authorId;
@override final  String authorName;
@override final  String title;
@override final  String description;
@override final  SpotCategory category;
@override final  double lat;
@override final  double lng;
@override final  String address;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

/// Photos captured offline, not uploaded yet.
 final  List<String> _localPhotoPaths;
/// Photos captured offline, not uploaded yet.
@override@JsonKey() List<String> get localPhotoPaths {
  if (_localPhotoPaths is EqualUnmodifiableListView) return _localPhotoPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_localPhotoPaths);
}

@override final  String? thumbUrl;
/// Optional short video played in the feed.
@override final  String? videoUrl;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int ratingCount;
@override@JsonKey() final  int likesCount;
@override@JsonKey() final  int commentsCount;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;
/// Created or edited offline, not yet on the server.
@override@JsonKey() final  bool isPendingSync;

/// Create a copy of Spot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpotCopyWith<_Spot> get copyWith => __$SpotCopyWithImpl<_Spot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Spot&&(identical(other.id, id) || other.id == id)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.address, address) || other.address == address)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&const DeepCollectionEquality().equals(other.localPhotoPaths, _localPhotoPaths)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.ratingCount, ratingCount) || other.ratingCount == ratingCount)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isPendingSync, isPendingSync) || other.isPendingSync == isPendingSync));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,authorId,authorName,title,description,category,lat,lng,address,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_photoUrls),const DeepCollectionEquality().hash(_localPhotoPaths),thumbUrl,videoUrl,ratingAvg,ratingCount,likesCount,commentsCount,createdAt,updatedAt,isPendingSync]);
}

@override
String toString() {
    return 'Spot(id: $id, authorId: $authorId, authorName: $authorName, title: $title, description: $description, category: $category, lat: $lat, lng: $lng, address: $address, tags: $tags, photoUrls: $photoUrls, localPhotoPaths: $localPhotoPaths, thumbUrl: $thumbUrl, videoUrl: $videoUrl, ratingAvg: $ratingAvg, ratingCount: $ratingCount, likesCount: $likesCount, commentsCount: $commentsCount, createdAt: $createdAt, updatedAt: $updatedAt, isPendingSync: $isPendingSync)';
}


}

/// @nodoc
abstract mixin class _$SpotCopyWith<$Res> implements $SpotCopyWith<$Res> {
  factory _$SpotCopyWith(_Spot value, $Res Function(_Spot) _then) = __$SpotCopyWithImpl;
@override @useResult
$Res call({
 String id, String authorId, String authorName, String title, String description, SpotCategory category, double lat, double lng, String address, List<String> tags, List<String> photoUrls, List<String> localPhotoPaths, String? thumbUrl, String? videoUrl, double ratingAvg, int ratingCount, int likesCount, int commentsCount, DateTime createdAt, DateTime? updatedAt, bool isPendingSync
});




}
/// @nodoc
class __$SpotCopyWithImpl<$Res>
    implements _$SpotCopyWith<$Res> {
  __$SpotCopyWithImpl(this._self, this._then);

  final _Spot _self;
  final $Res Function(_Spot) _then;

/// Create a copy of Spot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? authorId = null,Object? authorName = null,Object? title = null,Object? description = null,Object? category = null,Object? lat = null,Object? lng = null,Object? address = null,Object? tags = null,Object? photoUrls = null,Object? localPhotoPaths = null,Object? thumbUrl = freezed,Object? videoUrl = freezed,Object? ratingAvg = null,Object? ratingCount = null,Object? likesCount = null,Object? commentsCount = null,Object? createdAt = null,Object? updatedAt = freezed,Object? isPendingSync = null,}) {
  return _then(_Spot(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as SpotCategory,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,localPhotoPaths: null == localPhotoPaths ? _self._localPhotoPaths : localPhotoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,ratingCount: null == ratingCount ? _self.ratingCount : ratingCount // ignore: cast_nullable_to_non_nullable
as int,likesCount: null == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isPendingSync: null == isPendingSync ? _self.isPendingSync : isPendingSync // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

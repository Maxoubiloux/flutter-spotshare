// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spot_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpotDto _$SpotDtoFromJson(Map<String, dynamic> json) => SpotDto(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  authorName: json['authorName'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  category: json['category'] as String,
  address: json['address'] as String,
  geo: GeoDto.fromJson(json['geo'] as Map<String, dynamic>),
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
  updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  photoUrls:
      (json['photoUrls'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  thumbUrl: json['thumbUrl'] as String?,
  videoUrl: json['videoUrl'] as String?,
  ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
  ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
  likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
  commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SpotDtoToJson(SpotDto instance) => <String, dynamic>{
  'id': instance.id,
  'authorId': instance.authorId,
  'authorName': instance.authorName,
  'title': instance.title,
  'description': instance.description,
  'category': instance.category,
  'address': instance.address,
  'geo': instance.geo.toJson(),
  'tags': instance.tags,
  'photoUrls': instance.photoUrls,
  'thumbUrl': instance.thumbUrl,
  'videoUrl': instance.videoUrl,
  'ratingAvg': instance.ratingAvg,
  'ratingCount': instance.ratingCount,
  'likesCount': instance.likesCount,
  'commentsCount': instance.commentsCount,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'updatedAt': const TimestampConverter().toJson(instance.updatedAt),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geo_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoDto _$GeoDtoFromJson(Map<String, dynamic> json) => GeoDto(
  geohash: json['geohash'] as String,
  geopoint: const GeoPointConverter().fromJson(json['geopoint']),
);

Map<String, dynamic> _$GeoDtoToJson(GeoDto instance) => <String, dynamic>{
  'geohash': instance.geohash,
  'geopoint': const GeoPointConverter().toJson(instance.geopoint),
};

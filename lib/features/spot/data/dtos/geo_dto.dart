import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:spotshare/features/spot/data/dtos/firestore_converters.dart';

part 'geo_dto.g.dart';

/// The `geo` field of a spot document, in the format expected by
/// geoflutterfire_plus: `{geohash, geopoint}`.
///
/// The geohash encodes the position as a string whose prefix is shared by
/// nearby points, which is what makes proximity queries possible.
@JsonSerializable()
class GeoDto {
  const GeoDto({required this.geohash, required this.geopoint});

  factory GeoDto.fromJson(Map<String, dynamic> json) => _$GeoDtoFromJson(json);

  final String geohash;

  @GeoPointConverter()
  final GeoPoint geopoint;

  Map<String, dynamic> toJson() => _$GeoDtoToJson(this);
}

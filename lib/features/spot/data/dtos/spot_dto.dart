import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:spotshare/features/spot/data/dtos/firestore_converters.dart';
import 'package:spotshare/features/spot/data/dtos/geo_dto.dart';

part 'spot_dto.g.dart';

/// A `spots/{id}` Firestore document, field for field (see data-model.md).
///
/// Never leaves the data layer: the repository maps it to a `Spot`.
@JsonSerializable(explicitToJson: true)
class SpotDto {
  const SpotDto({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.geo,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.photoUrls = const [],
    this.thumbUrl,
    this.videoUrl,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
  });

  /// The id is the document id, not a field of the document.
  factory SpotDto.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      SpotDto.fromJson({...?doc.data(), 'id': doc.id});

  factory SpotDto.fromJson(Map<String, dynamic> json) =>
      _$SpotDtoFromJson(json);

  final String id;
  final String authorId;
  final String authorName;
  final String title;
  final String description;

  /// `SpotCategory.name`, kept as a string here: an unknown value written by
  /// a newer app version must not break the parsing.
  final String category;
  final String address;
  final GeoDto geo;
  final List<String> tags;
  final List<String> photoUrls;
  final String? thumbUrl;
  final String? videoUrl;

  // Counters written only by Cloud Functions.
  final double ratingAvg;
  final int ratingCount;
  final int likesCount;
  final int commentsCount;

  @TimestampConverter()
  final DateTime createdAt;
  @TimestampConverter()
  final DateTime updatedAt;

  /// Document data, without the id (which is the document id).
  Map<String, dynamic> toJson() => _$SpotDtoToJson(this)..remove('id');
}

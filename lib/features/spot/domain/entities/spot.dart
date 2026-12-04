import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

export 'package:spotshare/features/spot/domain/entities/spot_category.dart';

part 'spot.freezed.dart';

/// A shared place, as seen by the whole app.
///
/// Pure Dart: Firestore documents and Drift rows are mapped to this entity
/// in the data layer.
@freezed
abstract class Spot with _$Spot {
  const factory Spot({
    required String id,
    required String authorId,
    required String authorName,
    required String title,
    required String description,
    required SpotCategory category,
    required double lat,
    required double lng,
    required String address,
    @Default(<String>[]) List<String> tags,
    @Default(<String>[]) List<String> photoUrls,

    /// Photos captured offline, not uploaded yet.
    @Default(<String>[]) List<String> localPhotoPaths,
    String? thumbUrl,

    /// Optional short video played in the feed.
    String? videoUrl,
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @Default(0) int likesCount,
    @Default(0) int commentsCount,
    required DateTime createdAt,
    DateTime? updatedAt,

    /// Created or edited offline, not yet on the server.
    @Default(false) bool isPendingSync,
  }) = _Spot;

  // Private constructor required by freezed to add custom getters.
  const Spot._();

  GeoPosition get position => GeoPosition(lat, lng);
}

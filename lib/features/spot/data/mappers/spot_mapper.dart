import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/dtos/spot_dto.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Conversions between the three shapes of a spot:
//   Firestore document (SpotDto)  ->  Drift row (SpotRow)  ->  entity (Spot)
// The UI only ever sees `Spot`.

/// Parses a stored category; an unknown value falls back to `other`.
SpotCategory spotCategoryFromName(String name) =>
    SpotCategory.values.asNameMap()[name] ?? SpotCategory.other;

extension SpotDtoMapper on SpotDto {
  Spot toEntity() => Spot(
    id: id,
    authorId: authorId,
    authorName: authorName,
    title: title,
    description: description,
    category: spotCategoryFromName(category),
    lat: geo.geopoint.latitude,
    lng: geo.geopoint.longitude,
    address: address,
    tags: tags,
    photoUrls: photoUrls,
    thumbUrl: thumbUrl,
    videoUrl: videoUrl,
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    likesCount: likesCount,
    commentsCount: commentsCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// Row written in the local cache when the server sends this spot.
  SpotsTableCompanion toCompanion(DateTime cachedAt) =>
      SpotsTableCompanion.insert(
        id: id,
        authorId: authorId,
        authorName: authorName,
        title: title,
        description: description,
        category: category,
        tags: tags,
        address: address,
        lat: geo.geopoint.latitude,
        lng: geo.geopoint.longitude,
        geohash: geo.geohash,
        photoUrls: photoUrls,
        thumbUrl: Value(thumbUrl),
        videoUrl: Value(videoUrl),
        ratingAvg: Value(ratingAvg),
        ratingCount: Value(ratingCount),
        likesCount: Value(likesCount),
        commentsCount: Value(commentsCount),
        // Server data is by definition synced.
        isPendingSync: const Value(false),
        createdAt: createdAt,
        updatedAt: updatedAt,
        cachedAt: cachedAt,
      );
}

extension SpotRowMapper on SpotRow {
  Spot toEntity() => Spot(
    id: id,
    authorId: authorId,
    authorName: authorName,
    title: title,
    description: description,
    category: spotCategoryFromName(category),
    lat: lat,
    lng: lng,
    address: address,
    tags: tags,
    photoUrls: photoUrls,
    localPhotoPaths: localPhotoPaths,
    thumbUrl: thumbUrl,
    videoUrl: videoUrl,
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    likesCount: likesCount,
    commentsCount: commentsCount,
    createdAt: createdAt,
    updatedAt: updatedAt,
    isPendingSync: isPendingSync,
  );
}

extension SpotEntityMapper on Spot {
  /// Row for a local write (creation / edition, F33 and F34).
  SpotsTableCompanion toCompanion(DateTime cachedAt) =>
      SpotsTableCompanion.insert(
        id: id,
        authorId: authorId,
        authorName: authorName,
        title: title,
        description: description,
        category: category.name,
        tags: tags,
        address: address,
        lat: lat,
        lng: lng,
        geohash: GeoFirePoint(GeoPoint(lat, lng)).geohash,
        photoUrls: photoUrls,
        localPhotoPaths: Value(localPhotoPaths),
        thumbUrl: Value(thumbUrl),
        videoUrl: Value(videoUrl),
        ratingAvg: Value(ratingAvg),
        ratingCount: Value(ratingCount),
        likesCount: Value(likesCount),
        commentsCount: Value(commentsCount),
        isPendingSync: Value(isPendingSync),
        createdAt: createdAt,
        updatedAt: updatedAt ?? createdAt,
        cachedAt: cachedAt,
      );
}

import 'package:spotshare/features/social/data/dtos/favorite_dto.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

FavoriteSpot favoriteFromDto(FavoriteDto dto) {
  return FavoriteSpot(
    spotId: dto.spotId,
    title: dto.title,
    thumbUrl: dto.thumbUrl,
    createdAt: dto.createdAt,
  );
}

/// Copies what the favourites list shows from [spot].
FavoriteDto favoriteDtoFromSpot(Spot spot, DateTime createdAt) {
  return FavoriteDto(
    spotId: spot.id,
    title: spot.title,
    thumbUrl: spot.thumbUrl ?? spot.photoUrls.firstOrNull,
    createdAt: createdAt,
  );
}

// Like <-> JSON, to keep a like or an unlike in the outbox.

Map<String, Object?> likeToJson(FavoriteDto favorite, {required bool liked}) =>
    {
      'liked': liked,
      'title': favorite.title,
      'thumbUrl': favorite.thumbUrl,
      'createdAt': favorite.createdAt.millisecondsSinceEpoch,
    };

FavoriteDto favoriteDtoFromJson(String spotId, Map<String, Object?> json) =>
    FavoriteDto(
      spotId: spotId,
      title: json['title']! as String,
      thumbUrl: json['thumbUrl'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']! as int),
    );

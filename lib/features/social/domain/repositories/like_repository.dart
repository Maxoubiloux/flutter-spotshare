import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Likes and favourites. One like = one favourite: both are written or
/// removed together.
abstract interface class LikeRepository {
  /// `true` while [uid] likes [spotId].
  Stream<bool> watchIsLiked({required String spotId, required String uid});

  /// Spots liked by [uid], newest first.
  Stream<List<FavoriteSpot>> watchFavorites(String uid);

  /// Likes ([liked] `true`) or unlikes [spot] for [uid].
  ///
  /// The likes counter of the spot is not written here: a Cloud Function
  /// keeps it up to date.
  Future<Result<void>> setLiked({
    required Spot spot,
    required String uid,
    required bool liked,
  });
}

import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';

abstract interface class RatingRepository {
  /// Latest reviews of a spot, newest first.
  Stream<List<Review>> watchReviews(String spotId, {int limit = 20});

  /// Review of the user [uid] on [spotId], or `null` if they have not rated it.
  Stream<Review?> watchMyReview({required String spotId, required String uid});

  /// Creates or replaces the review of `review.userId` (one per user).
  Future<Result<void>> rate(Review review);

  Future<Result<void>> deleteMyReview({
    required String spotId,
    required String uid,
  });
}

import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/repositories/rating_repository.dart';
import 'package:spotshare/features/social/domain/value_objects/rating_value.dart';

/// Rates a spot for the signed-in user (creates or updates their review).
class RateSpot {
  const RateSpot(
    this._repository, {
    required this.currentUser,
    required this.clock,
  });

  static const maxCommentLength = 500;

  final RatingRepository _repository;

  /// The signed-in user, or `null` when signed out. Read at call time.
  final AppUser? Function() currentUser;
  final DateTime Function() clock;

  Future<Result<void>> call({
    required String spotId,
    required int value,
    String? comment,
  }) async {
    final user = currentUser();
    if (user == null) {
      return const Err(AuthFailure('signed-out'));
    }

    final rating = RatingValue.create(value);
    if (rating case Err(:final failure)) {
      return Err(failure);
    }

    // The review text is optional: blank text is stored as "no text".
    final text = comment?.trim() ?? '';
    if (text.length > maxCommentLength) {
      return const Err(ValidationFailure('review-length', field: 'comment'));
    }

    return _repository.rate(
      Review(
        spotId: spotId,
        userId: user.uid,
        userName: user.displayName ?? '',
        userAvatar: user.photoUrl,
        value: value,
        comment: text.isEmpty ? null : text,
        createdAt: clock(),
      ),
    );
  }
}

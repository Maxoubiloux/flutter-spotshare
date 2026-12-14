import 'package:freezed_annotation/freezed_annotation.dart';

part 'review.freezed.dart';

/// The rating of a spot by one user (1 to 5 stars), with an optional text.
///
/// There is at most one review per user and spot: it is stored at
/// `spots/{spotId}/ratings/{userId}`, so rating again replaces it.
@freezed
abstract class Review with _$Review {
  const factory Review({
    required String spotId,
    required String userId,
    required String userName,
    String? userAvatar,

    /// Number of stars, checked by `RatingValue` before saving.
    required int value,
    String? comment,

    /// Date of the last change (rating again updates it).
    required DateTime createdAt,
  }) = _Review;
}

import 'package:spotshare/features/social/data/dtos/review_dto.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';

Review reviewFromDto(ReviewDto dto, String spotId) {
  return Review(
    spotId: spotId,
    userId: dto.userId,
    userName: dto.userName,
    userAvatar: dto.userAvatar,
    value: dto.value,
    comment: dto.comment,
    createdAt: dto.createdAt,
  );
}

ReviewDto reviewToDto(Review review) {
  return ReviewDto(
    userId: review.userId,
    userName: review.userName,
    userAvatar: review.userAvatar,
    value: review.value,
    comment: review.comment,
    createdAt: review.createdAt,
  );
}

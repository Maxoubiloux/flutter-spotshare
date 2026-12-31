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

// Review <-> JSON, to keep a review in the outbox.

Map<String, Object?> reviewToJson(Review review) => {
  'userId': review.userId,
  'userName': review.userName,
  'userAvatar': review.userAvatar,
  'value': review.value,
  'comment': review.comment,
  'createdAt': review.createdAt.millisecondsSinceEpoch,
};

Review reviewFromJson(String spotId, Map<String, Object?> json) => Review(
  spotId: spotId,
  userId: json['userId']! as String,
  userName: json['userName']! as String,
  userAvatar: json['userAvatar'] as String?,
  value: json['value']! as int,
  comment: json['comment'] as String?,
  createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']! as int),
);

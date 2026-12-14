import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore shape of `spots/{spotId}/ratings/{uid}`.
///
/// The user id is the document id (not a field): this is what guarantees
/// one review per user.
class ReviewDto {
  const ReviewDto({
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.value,
    this.comment,
    required this.createdAt,
  });

  factory ReviewDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    return ReviewDto(
      userId: document.id,
      userName: data['userName'] as String? ?? '',
      userAvatar: data['userAvatar'] as String?,
      value: (data['value'] as num).toInt(),
      comment: data['comment'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  final String userId;
  final String userName;
  final String? userAvatar;
  final int value;
  final String? comment;
  final DateTime createdAt;

  Map<String, dynamic> toFirestore() {
    return {
      'value': value,
      'comment': comment,
      'userName': userName,
      'userAvatar': userAvatar,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

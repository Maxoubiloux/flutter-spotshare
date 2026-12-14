import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore shape of `users/{uid}/favorites/{spotId}`.
class FavoriteDto {
  const FavoriteDto({
    required this.spotId,
    required this.title,
    this.thumbUrl,
    required this.createdAt,
  });

  factory FavoriteDto.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return FavoriteDto(
      spotId: document.id,
      title: data['title'] as String,
      thumbUrl: data['thumbUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  final String spotId;
  final String title;
  final String? thumbUrl;
  final DateTime createdAt;

  Map<String, dynamic> toFirestore() {
    return {
      'spotId': spotId,
      'title': title,
      'thumbUrl': thumbUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

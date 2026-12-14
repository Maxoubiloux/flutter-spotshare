import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/social/data/dtos/review_dto.dart';

class RatingRemoteDataSource {
  const RatingRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ratings(String spotId) {
    return _firestore.collection('spots').doc(spotId).collection('ratings');
  }

  Stream<List<ReviewDto>> watchReviews(String spotId, {required int limit}) {
    return _ratings(spotId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ReviewDto.fromFirestore).toList());
  }

  Stream<ReviewDto?> watchReview(String spotId, String uid) {
    return _ratings(spotId)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? ReviewDto.fromFirestore(doc) : null);
  }

  /// `set` on `ratings/{uid}`: creates the review the first time and
  /// replaces it afterwards, so a user can never have two reviews.
  Future<void> setReview(String spotId, ReviewDto review) {
    return _ratings(spotId).doc(review.userId).set(review.toFirestore());
  }

  Future<void> deleteReview(String spotId, String uid) {
    return _ratings(spotId).doc(uid).delete();
  }
}

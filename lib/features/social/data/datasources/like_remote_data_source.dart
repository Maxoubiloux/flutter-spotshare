import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/social/data/dtos/favorite_dto.dart';

/// Firestore access for likes:
/// - `spots/{spotId}/likes/{uid}`: the public like, counted by a Function;
/// - `users/{uid}/favorites/{spotId}`: the private "my favourites" copy.
class LikeRemoteDataSource {
  const LikeRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _like(String spotId, String uid) {
    return _firestore.doc('spots/$spotId/likes/$uid');
  }

  CollectionReference<Map<String, dynamic>> _favorites(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  Stream<bool> watchIsLiked({required String spotId, required String uid}) {
    return _like(spotId, uid).snapshots().map((snapshot) => snapshot.exists);
  }

  /// Read on the server, never from the Firestore cache.
  Future<bool> isLiked({required String spotId, required String uid}) async =>
      (await _like(spotId, uid).get(const GetOptions(source: Source.server)))
          .exists;

  Stream<List<FavoriteDto>> watchFavorites(String uid) {
    return _favorites(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(FavoriteDto.fromFirestore).toList(),
        );
  }

  /// Writes the like and the favourite in one batch: both or neither.
  Future<void> like({required String uid, required FavoriteDto favorite}) {
    final batch = _firestore.batch()
      ..set(_like(favorite.spotId, uid), {
        'createdAt': Timestamp.fromDate(favorite.createdAt),
      })
      ..set(_favorites(uid).doc(favorite.spotId), favorite.toFirestore());
    return batch.commit();
  }

  /// Deletes the like and the favourite in one batch.
  Future<void> unlike({required String spotId, required String uid}) {
    final batch = _firestore.batch()
      ..delete(_like(spotId, uid))
      ..delete(_favorites(uid).doc(spotId));
    return batch.commit();
  }
}

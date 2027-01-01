import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/social/data/dtos/comment_dto.dart';

class CommentRemoteDataSource {
  const CommentRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _comments(String spotId) {
    return _firestore.collection('spots').doc(spotId).collection('comments');
  }

  Stream<List<CommentDto>> watchComments(String spotId, {required int limit}) {
    return _comments(spotId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(CommentDto.fromFirestore).toList(),
        );
  }

  /// Read on the server, never from the Firestore cache.
  Future<bool> exists(String spotId, String commentId) async =>
      (await _comments(spotId)
              .doc(commentId)
              .get(const GetOptions(source: Source.server)))
          .exists;

  Future<void> addComment(String spotId, CommentDto comment) {
    return _comments(spotId).doc(comment.id).set(comment.toFirestore());
  }

  Future<void> deleteComment(String spotId, String commentId) {
    return _comments(spotId).doc(commentId).delete();
  }
}

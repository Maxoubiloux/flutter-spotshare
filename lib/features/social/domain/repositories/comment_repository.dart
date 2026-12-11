import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';

abstract interface class CommentRepository {
  Stream<List<Comment>> watchComments(String spotId, {int limit = 50});

  Future<Result<Comment>> addComment(Comment comment);

  Future<Result<void>> deleteComment({
    required String spotId,
    required String commentId,
  });
}

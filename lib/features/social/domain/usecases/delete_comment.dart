import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';

class DeleteComment {
  const DeleteComment(this._repository);

  final CommentRepository _repository;

  Future<Result<void>> call({
    required String spotId,
    required String commentId,
  }) {
    return _repository.deleteComment(spotId: spotId, commentId: commentId);
  }
}

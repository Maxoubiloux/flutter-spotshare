import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/social/domain/value_objects/comment_text.dart';

class AddComment {
  const AddComment(
    this._repository, {
    required this.newId,
    required this.clock,
  });

  final CommentRepository _repository;
  final String Function() newId;
  final DateTime Function() clock;

  Future<Result<Comment>> call({
    required String spotId,
    required AppUser author,
    required String text,
  }) async {
    final failure = CommentText.validate(text);
    if (failure != null) {
      return Err(failure);
    }

    return _repository.addComment(
      Comment(
        id: newId(),
        spotId: spotId,
        authorId: author.uid,
        authorName: author.displayName ?? '',
        authorAvatar: author.photoUrl,
        text: text.trim(),
        createdAt: clock(),
      ),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';
import 'package:spotshare/features/social/domain/usecases/delete_comment.dart';

class MockCommentRepository extends Mock implements CommentRepository {}

void main() {
  const author = AppUser(
    uid: 'user-1',
    email: 'user@example.com',
    displayName: 'Camille',
    photoUrl: 'https://example.com/avatar.png',
  );
  final date = DateTime.utc(2026, 12, 11);
  late MockCommentRepository repository;
  late AddComment addComment;

  setUp(() {
    repository = MockCommentRepository();
    addComment = AddComment(
      repository,
      newId: () => 'comment-1',
      clock: () => date,
    );
  });

  test('rejects blank text', () async {
    final result = await addComment(
      spotId: 'spot-1',
      author: author,
      text: '  \n ',
    );
    expect(result, isA<Err<Comment>>());
    verifyZeroInteractions(repository);
  });

  test('rejects text longer than 500 characters', () async {
    final result = await addComment(
      spotId: 'spot-1',
      author: author,
      text: 'a' * 501,
    );
    expect(result, isA<Err<Comment>>());
    verifyZeroInteractions(repository);
  });

  test('builds comment with client uuid and author', () async {
    final text = 'a' * 500;
    final expected = Comment(
      id: 'comment-1',
      spotId: 'spot-1',
      authorId: author.uid,
      authorName: 'Camille',
      authorAvatar: author.photoUrl,
      text: text,
      createdAt: date,
    );
    when(() => repository.addComment(expected))
        .thenAnswer((_) async => Success(expected));

    final result = await addComment(
      spotId: 'spot-1',
      author: author,
      text: ' $text ',
    );
    expect(unwrap(result), expected);
    verify(() => repository.addComment(expected)).called(1);
  });

  test('deletes the comment through the repository', () async {
    when(
      () => repository.deleteComment(spotId: 'spot-1', commentId: 'comment-1'),
    ).thenAnswer((_) async => const Success<void>(null));

    final result = await DeleteComment(repository)(
      spotId: 'spot-1',
      commentId: 'comment-1',
    );
    expect(result, isA<Success<void>>());
    verify(
      () => repository.deleteComment(spotId: 'spot-1', commentId: 'comment-1'),
    ).called(1);
  });
}

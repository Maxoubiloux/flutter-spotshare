import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';
import 'package:spotshare/features/social/presentation/controllers/comment_composer_controller.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

class MockAddComment extends Mock implements AddComment {}

void main() {
  const author = AppUser(uid: 'user-1', email: 'user@example.com');
  late MockAddComment addComment;

  setUp(() {
    addComment = MockAddComment();
  });

  ProviderContainer containerFor(AppUser? user) {
    return ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWithValue(AsyncData(user)),
        addCommentProvider.overrideWithValue(addComment),
      ],
    );
  }

  test('emits loading then success and clears state on reset', () async {
    final container = containerFor(author);
    final states = <SubmitState>[];
    container.listen(
      commentComposerControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );

    final comment = Comment(
      id: 'comment-1',
      spotId: 'spot-1',
      authorId: author.uid,
      authorName: '',
      text: 'Salut !',
      createdAt: DateTime.utc(2026, 12, 11),
    );
    when(() => addComment(spotId: 'spot-1', author: author, text: 'Salut !'))
        .thenAnswer((_) async => Success(comment));

    final controller = container.read(
      commentComposerControllerProvider.notifier,
    );
    await controller.submit(spotId: 'spot-1', text: 'Salut !');
    controller.reset();

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitSuccess>().having((state) => state.id, 'id', 'comment-1'),
      isA<SubmitInitial>(),
    ]);
  });

  test('requires a signed-in author before calling the use case', () async {
    final container = containerFor(null);
    container.listen(commentComposerControllerProvider, (_, _) {});

    final controller = container.read(
      commentComposerControllerProvider.notifier,
    );
    await controller.submit(spotId: 'spot-1', text: 'Salut !');

    expect(
      container.read(commentComposerControllerProvider),
      isA<SubmitFailure>().having(
        (state) => state.failure,
        'failure',
        isA<PermissionFailure>(),
      ),
    );
    verifyZeroInteractions(addComment);
  });
}

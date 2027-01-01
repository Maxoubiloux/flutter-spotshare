import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/comments_sheet.dart';

import '../../../../helpers/pump_app.dart';

class MockAddComment extends Mock implements AddComment {}

void main() {
  testWidgets('shows empty state then the new comment after sending', (
    tester,
  ) async {
    const spotId = 'spot-1';
    const author = AppUser(uid: 'user-1', email: 'user@example.com');
    final stream = StreamController<List<Comment>>.broadcast();
    addTearDown(stream.close);
    final addComment = MockAddComment();
    final pending = Completer<Result<Comment>>();
    final comment = Comment(
      id: 'comment-1',
      spotId: spotId,
      authorId: author.uid,
      authorName: 'Camille',
      text: 'Super endroit !',
      createdAt: DateTime.utc(2026, 12, 11),
    );
    when(() => addComment(spotId: spotId, author: author, text: comment.text))
        .thenAnswer((_) => pending.future);

    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => CommentsSheet.show(context, spotId),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(author)),
        addCommentProvider.overrideWithValue(addComment),
        commentsProvider(spotId).overrideWith((ref) => stream.stream),
      ],
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pump();
    stream.add([]);
    await tester.pumpAndSettle();
    expect(find.text('Soyez le premier à commenter'), findsOneWidget);

    final ratio = tester.view.devicePixelRatio;
    const keyboardHeight = 240.0;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight * ratio);
    addTearDown(tester.view.resetViewInsets);

    await tester.enterText(find.byType(TextField), comment.text);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(TextField)).dy,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / ratio - keyboardHeight,
      ),
    );
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, false);

    stream.add([comment]);
    pending.complete(Success(comment));
    await tester.pumpAndSettle();
    expect(find.text('Soyez le premier à commenter'), findsNothing);
    expect(find.text(comment.text), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets('covers the floating button of the shell', (tester) async {
    await tester.pumpApp(
      Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        // Like a tab of the shell: its own navigator under the button.
        body: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => TextButton(
              onPressed: () => CommentsSheet.show(context, 'spot-1'),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(null)),
        commentsProvider('spot-1').overrideWith((ref) => Stream.value([])),
      ],
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton).hitTestable(), findsNothing);
  });
}

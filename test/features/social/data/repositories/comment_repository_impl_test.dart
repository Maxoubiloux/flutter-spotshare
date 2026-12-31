import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/dtos/comment_dto.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';

import '../../../../helpers/sync_helpers.dart';

class MockCommentRemoteDataSource extends Mock
    implements CommentRemoteDataSource {}

void main() {
  const spotId = 'spot-1';
  const commentId = 'comment-1';
  final now = DateTime.utc(2026, 12, 11);
  late MockCommentRemoteDataSource remote;
  late CommentRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      CommentDto(
        id: '',
        authorId: '',
        authorName: '',
        text: '',
        createdAt: now,
      ),
    );
  });

  late AppDatabase db;

  tearDown(() => db.close());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = MockCommentRemoteDataSource();
    repository = CommentRepositoryImpl(remote, testWriter(db, uid: 'user-1'));
  });

  test('watchComments preserves the order from the remote query', () async {
    final newest = CommentDto(
      id: 'new',
      authorId: 'user-1',
      authorName: 'Camille',
      text: 'New comment',
      createdAt: now,
    );
    final oldest = CommentDto(
      id: 'old',
      authorId: 'user-1',
      authorName: 'Camille',
      text: 'Old comment',
      createdAt: now.subtract(const Duration(days: 1)),
    );
    when(() => remote.watchComments(spotId, limit: 50))
        .thenAnswer((_) => Stream.value([newest, oldest]));

    final result = await repository.watchComments(spotId).first;
    expect(result.map((comment) => comment.id), ['new', 'old']);
    expect(result.first.spotId, spotId);
    expect(result.first.createdAt, now);
  });

  test('addComment passes the document id and Firestore fields', () async {
    final comment = Comment(
      id: commentId,
      spotId: spotId,
      authorId: 'user-1',
      authorName: 'Camille',
      authorAvatar: 'https://example.com/avatar.png',
      text: 'Salut !',
      createdAt: now,
    );
    when(() => remote.addComment(spotId, any())).thenAnswer((_) async {});

    expect(unwrap(await repository.addComment(comment)), comment);
    final captured =
        verify(() => remote.addComment(spotId, captureAny())).captured.single
            as CommentDto;
    expect(captured.id, commentId);
    expect(captured.toFirestore(), {
      'authorId': 'user-1',
      'authorName': 'Camille',
      'authorAvatar': 'https://example.com/avatar.png',
      'text': 'Salut !',
      'createdAt': Timestamp.fromDate(now),
    });
  });

  test('deleteComment reports a Firestore permission error', () async {
    when(() => remote.deleteComment(spotId, commentId)).thenAnswer((_) async {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    });

    final result = await repository.deleteComment(
      spotId: spotId,
      commentId: commentId,
    );
    expect(
      result.fold((_) => null, (failure) => failure),
      isA<PermissionFailure>(),
    );
  });
}

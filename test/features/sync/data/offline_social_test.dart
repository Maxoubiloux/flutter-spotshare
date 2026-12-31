import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/data/repositories/like_repository_impl.dart';
import 'package:spotshare/features/social/data/repositories/rating_repository_impl.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/sync/data/handlers/add_comment_handler.dart';
import 'package:spotshare/features/sync/data/handlers/rate_spot_handler.dart';
import 'package:spotshare/features/sync/data/handlers/toggle_like_handler.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/data/sync_service.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/sync_helpers.dart';

/// Likes, comments and reviews made offline: visible at once, then sent.
void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late OfflineWriter writer;
  late bool online;
  late LikeRepositoryImpl likes;
  late CommentRepositoryImpl comments;
  late RatingRepositoryImpl ratings;
  late SyncService sync;
  final id = fakeSpot.id;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    online = false;
    writer = testWriter(db, isOnline: () => online);
    final like = LikeRemoteDataSource(firestore);
    final comment = CommentRemoteDataSource(firestore);
    final rating = RatingRemoteDataSource(firestore);
    likes = LikeRepositoryImpl(like, writer, clock: () => fixedNow);
    comments = CommentRepositoryImpl(comment, writer);
    ratings = RatingRepositoryImpl(rating, writer);
    sync = SyncService(
      outbox: writer.outbox,
      handlers: {
        PendingOpType.toggleLike: ToggleLikeHandler(like),
        PendingOpType.addComment: AddCommentHandler(comment),
        PendingOpType.rateSpot: RateSpotHandler(rating),
      },
      isOnline: () async => online,
      clock: () => fixedNow,
      currentUid: () => 'u1',
    );
  });
  tearDown(() async {
    await sync.dispose();
    await db.close();
  });

  Future<bool> exists(String path) async =>
      (await firestore.doc(path).get()).exists;
  Future<void> setLiked({required bool liked}) =>
      likes.setLiked(spot: fakeSpot, uid: 'u1', liked: liked);
  Future<void> goOnline() async {
    online = true;
    await sync.syncNow();
    expect(await writer.outbox.watchOps().first, isEmpty);
  }

  Comment newComment() => Comment(
    id: 'c1',
    spotId: id,
    authorId: 'u1',
    authorName: 'Alice',
    text: 'Salut',
    createdAt: fixedNow,
  );

  test('a like made offline is shown, then sent', () async {
    await setLiked(liked: true);
    expect(await likes.watchIsLiked(spotId: id, uid: 'u1').first, isTrue);
    expect((await likes.watchFavorites('u1').first).single.spotId, id);
    expect(await exists('spots/$id/likes/u1'), isFalse);

    await goOnline();
    expect(await exists('spots/$id/likes/u1'), isTrue);
    expect(await exists('users/u1/favorites/$id'), isTrue);
    expect(await likes.watchIsLiked(spotId: id, uid: 'u1').first, isTrue);
  });

  test('like then unlike in the same second ends unliked', () async {
    await setLiked(liked: true);
    await setLiked(liked: false);
    expect(await likes.watchIsLiked(spotId: id, uid: 'u1').first, isFalse);
    expect(await likes.watchFavorites('u1').first, isEmpty);
    await goOnline();
    expect(await exists('spots/$id/likes/u1'), isFalse);
  });

  test('back online, a new action queues behind the waiting ones', () async {
    await setLiked(liked: true);
    online = true;
    // Sent directly, it would be undone by the like still in the queue.
    await setLiked(liked: false);
    expect(await writer.outbox.watchOps().first, hasLength(2));
    await goOnline();
    expect(await exists('spots/$id/likes/u1'), isFalse);
  });

  test('a comment made offline is shown as pending, then sent', () async {
    expect(await comments.addComment(newComment()), isA<Success<Comment>>());
    expect((await comments.watchComments(id).first).single.isPendingSync, true);

    await goOnline();
    final sent = (await comments.watchComments(id).first).single;
    expect(sent.text, 'Salut');
    expect(sent.isPendingSync, isFalse);
  });

  test('a waiting comment can be deleted offline', () async {
    await comments.addComment(newComment());
    await comments.deleteComment(spotId: id, commentId: 'c1');
    expect(await comments.watchComments(id).first, isEmpty);
    await goOnline();
    expect(await exists('spots/$id/comments/c1'), isFalse);
  });

  test('a review made offline replaces mine, then is sent', () async {
    final review = Review(
      spotId: id,
      userId: 'u1',
      userName: 'Alice',
      value: 5,
      createdAt: fixedNow,
    );
    online = true;
    await ratings.rate(review.copyWith(value: 2));
    online = false;
    await ratings.rate(review);

    final mine = ratings.watchMyReview(spotId: id, uid: 'u1');
    expect((await mine.first)!.value, 5);
    expect((await ratings.watchReviews(id).first).single.value, 5);
    await goOnline();
    final doc = await firestore.doc('spots/$id/ratings/u1').get();
    expect(doc.data()!['value'], 5);
  });
}

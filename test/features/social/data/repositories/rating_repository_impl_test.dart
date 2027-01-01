import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/rating_repository_impl.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';

import '../../../../helpers/sync_helpers.dart';

void main() {
  const spotId = 'spot-1';
  const uid = 'user-1';
  // Local time: Firestore timestamps are read back as local dates.
  final now = DateTime(2026, 12, 14, 10);
  late FakeFirebaseFirestore firestore;
  late RatingRepositoryImpl repository;

  CollectionReference<Map<String, dynamic>> ratings() =>
      firestore.collection('spots').doc(spotId).collection('ratings');

  Review review({int value = 4, String? comment, DateTime? at}) => Review(
    spotId: spotId,
    userId: uid,
    userName: 'Camille',
    userAvatar: 'https://example.com/avatar.png',
    value: value,
    comment: comment,
    createdAt: at ?? now,
  );

  late AppDatabase db;

  tearDown(() => db.close());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    repository = RatingRepositoryImpl(
      RatingRemoteDataSource(firestore),
      testWriter(db, uid: 'user-1'),
    );
  });

  test('rate writes ratings/{uid}', () async {
    final result = await repository.rate(review(comment: 'Très calme'));

    expect(result, isA<Success<void>>());
    final doc = await ratings().doc(uid).get();
    expect(doc.data(), {
      'value': 4,
      'comment': 'Très calme',
      'userName': 'Camille',
      'userAvatar': 'https://example.com/avatar.png',
      'createdAt': Timestamp.fromDate(now),
    });
    // The client never touches the aggregates of the spot.
    final spot = await firestore.collection('spots').doc(spotId).get();
    expect(spot.data()?.containsKey('ratingAvg'), isNot(true));
  });

  test('rating twice overwrites the same document', () async {
    await repository.rate(review(value: 2, comment: 'Bof'));
    await repository.rate(review(value: 5));

    final docs = await ratings().get();
    expect(docs.docs, hasLength(1));
    expect(docs.docs.single.id, uid);
    expect(docs.docs.single.data()['value'], 5);
    expect(docs.docs.single.data()['comment'], isNull);
  });

  test('watchMyReview emits null, then the review, then null', () async {
    final events = repository.watchMyReview(spotId: spotId, uid: uid);
    final expectation = expectLater(
      events,
      emitsInOrder([isNull, review(), isNull]),
    );

    await pumpEventQueue();
    await repository.rate(review());
    await pumpEventQueue();
    await repository.deleteMyReview(spotId: spotId, uid: uid);
    await expectation;
  });

  test('watchReviews lists the newest reviews first', () async {
    await ratings().doc('old').set({
      'value': 3,
      'userName': 'Alex',
      'createdAt': Timestamp.fromDate(now.subtract(const Duration(days: 1))),
    });
    await repository.rate(review());

    final reviews = await repository.watchReviews(spotId).first;
    expect(reviews.map((r) => r.userId), [uid, 'old']);
    expect(reviews.last.spotId, spotId);
    expect(reviews.last.comment, isNull);
  });
}

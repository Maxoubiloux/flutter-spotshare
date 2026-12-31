import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/like_repository_impl.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/sync_helpers.dart';

void main() {
  const uid = 'u1';
  late FakeFirebaseFirestore firestore;
  late DateTime now;
  late LikeRepositoryImpl repository;

  DocumentReference<Map<String, dynamic>> likeDoc(String spotId) =>
      firestore.doc('spots/$spotId/likes/$uid');
  DocumentReference<Map<String, dynamic>> favoriteDoc(String spotId) =>
      firestore.doc('users/$uid/favorites/$spotId');

  late AppDatabase db;

  tearDown(() => db.close());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    now = fixedNow;
    repository = LikeRepositoryImpl(
      LikeRemoteDataSource(firestore),
      testWriter(db),
      clock: () => now,
    );
  });

  test('liking writes like and favorite documents', () async {
    final result = await repository.setLiked(
      spot: fakeSpot,
      uid: uid,
      liked: true,
    );

    expect(result, isA<Success<void>>());
    expect((await likeDoc(fakeSpot.id).get()).data(), {
      'createdAt': Timestamp.fromDate(now),
    });
    expect((await favoriteDoc(fakeSpot.id).get()).data(), {
      'spotId': fakeSpot.id,
      'title': fakeSpot.title,
      'thumbUrl': fakeSpot.thumbUrl ?? fakeSpot.photoUrls.first,
      'createdAt': Timestamp.fromDate(now),
    });
    expect(
      await repository.watchIsLiked(spotId: fakeSpot.id, uid: uid).first,
      isTrue,
    );
  });

  test('unliking deletes both documents', () async {
    await repository.setLiked(spot: fakeSpot, uid: uid, liked: true);

    final result = await repository.setLiked(
      spot: fakeSpot,
      uid: uid,
      liked: false,
    );

    expect(result, isA<Success<void>>());
    expect((await likeDoc(fakeSpot.id).get()).exists, isFalse);
    expect((await favoriteDoc(fakeSpot.id).get()).exists, isFalse);
    expect(
      await repository.watchIsLiked(spotId: fakeSpot.id, uid: uid).first,
      isFalse,
    );
  });

  test('watchFavorites returns newest first', () async {
    final older = fakeSpots[1];
    await repository.setLiked(spot: older, uid: uid, liked: true);
    now = fixedNow.add(const Duration(minutes: 5));
    await repository.setLiked(spot: fakeSpot, uid: uid, liked: true);

    final favorites = await repository.watchFavorites(uid).first;

    expect(favorites.map((favorite) => favorite.spotId), [
      fakeSpot.id,
      older.id,
    ]);
    expect(favorites.first.title, fakeSpot.title);
    expect(favorites.first.createdAt.toUtc(), now);
  });
}

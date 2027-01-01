import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/data/repositories/spot_repository_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/sync/data/repositories/outbox_repository_impl.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/sync_helpers.dart';

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late OutboxRepositoryImpl outbox;
  late int syncRequests;
  late SpotRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    outbox = testOutbox(db);
    syncRequests = 0;
    final connectivity = MockConnectivityService();
    when(() => connectivity.isOnline).thenAnswer((_) async => false);
    repository = SpotRepositoryImpl(
      remote: SpotRemoteDataSource(firestore),
      local: db.spotDao,
      connectivity: connectivity,
      clock: () => fixedNow,
      uuid: const Uuid(),
      currentAuthor: () => fakeUser,
      outbox: outbox,
      requestSync: () => syncRequests++,
    );
  });
  tearDown(() => db.close());

  Future<void> publish(Spot spot) =>
      firestore.collection('spots').doc(spot.id).set({
        'authorId': spot.authorId,
        'authorName': spot.authorName,
        'title': spot.title,
        'description': spot.description,
        'category': spot.category.name,
        'address': spot.address,
        'geo': GeoFirePoint(GeoPoint(spot.lat, spot.lng)).data,
        'photoUrls': spot.photoUrls,
        'createdAt': Timestamp.fromDate(spot.createdAt),
        'updatedAt': Timestamp.fromDate(spot.createdAt),
      });

  test('create offline stores pending row and enqueues op', () async {
    final result = await repository.create(validDraft);

    final spot = (result as Success<Spot>).value;
    final row = (await db.spotDao.getAll()).single;
    expect(row.id, spot.id);
    expect(row.isPendingSync, isTrue);
    expect(row.localPhotoPaths, validDraft.localPhotoPaths);

    final op = (await outbox.watchOps().first).single;
    expect(op.type, PendingOpType.createSpot);
    expect(op.entityId, spot.id);
    expect(op.uid, 'u1');
    // The form content survives the JSON round trip.
    expect(
      spotDraftFromJson(spot.id, op.payload),
      validDraft.copyWith(id: spot.id),
    );
    expect(syncRequests, 1);
  });

  test('the new spot is in the feed at once', () async {
    await repository.create(validDraft);
    final feed = await repository.watchFeed(limit: 10).first;
    expect(feed.single.title, validDraft.title);
    expect(feed.single.isPendingSync, isTrue);
  });

  test('remote refresh does not overwrite pending row', () async {
    await db.spotDao.upsert(fakeSpot.toCompanion(fixedNow));
    await publish(fakeSpot);
    await repository.update(
      validDraft.copyWith(id: fakeSpot.id, photoUrls: fakeSpot.photoUrls),
    );

    final sub = repository.watchSpot(fakeSpot.id).listen((_) {});
    await pumpEventQueue();
    await sub.cancel();

    final row = (await db.spotDao.getAll()).single;
    expect(row.title, validDraft.title);
    expect(row.thumbUrl, fakeSpot.thumbUrl);
    expect(row.likesCount, fakeSpot.likesCount);
  });

  test('a waiting spot cannot be edited a second time', () async {
    final created = await repository.create(validDraft) as Success<Spot>;
    final result = await repository.update(
      validDraft.copyWith(id: created.value.id),
    );
    expect((result as Err<Spot>).failure, isA<ValidationFailure>());
    expect(await outbox.watchOps().first, hasLength(1));
  });

  test('discarding a creation removes the row', () async {
    final created = await repository.create(validDraft) as Success<Spot>;
    final photos = await repository.discardLocalChanges(
      created.value.id,
      neverPublished: true,
    );
    expect(photos, validDraft.localPhotoPaths);
    expect(await db.spotDao.getAll(), isEmpty);
  });

  test('discarding an edition restores the server version', () async {
    await db.spotDao.upsert(fakeSpot.toCompanion(fixedNow));
    await publish(fakeSpot);
    await repository.update(validDraft.copyWith(id: fakeSpot.id));
    await repository.discardLocalChanges(fakeSpot.id, neverPublished: false);

    final row = (await db.spotDao.getAll()).single;
    expect(row.title, fakeSpot.title);
    expect(row.isPendingSync, isFalse);
  });
}

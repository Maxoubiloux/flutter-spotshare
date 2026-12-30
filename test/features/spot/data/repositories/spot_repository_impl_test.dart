import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';
import 'package:spotshare/features/media/domain/usecases/prepare_photos_for_upload.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/data/repositories/spot_repository_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

class _MockRemote extends Mock implements SpotRemoteDataSource {}

class _MockMedia extends Mock implements MediaRepository {}

class _MockUploads extends Mock implements PhotoUploadRepository {}

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late MockConnectivityService connectivity;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    connectivity = MockConnectivityService();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
  });
  tearDown(() => db.close());

  SpotRepositoryImpl repository({SpotRemoteDataSource? remote}) =>
      SpotRepositoryImpl(
        remote: remote ?? SpotRemoteDataSource(firestore),
        local: db.spotDao,
        connectivity: connectivity,
        clock: () => fixedNow,
        // Writing is covered by spot_repository_impl_write_test.dart.
        preparePhotos: PreparePhotosForUpload(_MockMedia()),
        uploads: _MockUploads(),
        uuid: const Uuid(),
        currentAuthor: () => null,
      );

  /// Puts a spot in the local cache only.
  Future<void> cache(Spot spot) =>
      db.spotDao.upsert(spot.toCompanion(fixedNow));

  /// Puts a spot on the server only.
  Future<void> publish(Spot spot) =>
      firestore.collection('spots').doc(spot.id).set({
        'authorId': spot.authorId,
        'authorName': spot.authorName,
        'title': spot.title,
        'description': spot.description,
        'category': spot.category.name,
        'address': spot.address,
        'geo': GeoFirePoint(GeoPoint(spot.lat, spot.lng)).data,
        'createdAt': Timestamp.fromDate(spot.createdAt),
        'updatedAt': Timestamp.fromDate(spot.createdAt),
      });

  List<String> ids(List<Spot> spots) => [for (final s in spots) s.id];

  group('watchFeed', () {
    test('watchFeed emits cached spots then remote updates', () async {
      await cache(fakeSpots[1]);
      await publish(fakeSpots[0]);

      await expectLater(
        repository().watchFeed(limit: 10).map(ids),
        emitsInOrder([
          [fakeSpots[1].id],
          // fakeSpots is sorted newest first.
          emitsThrough([fakeSpots[0].id, fakeSpots[1].id]),
        ]),
      );
    });

    test('watchFeed keeps cache when firestore fails', () async {
      await cache(fakeSpot);
      final remote = _MockRemote();
      when(
        () => remote.watchLatest(
          limit: any(named: 'limit'),
          category: any(named: 'category'),
        ),
      ).thenAnswer((_) => Stream.error(FirebaseException(plugin: 'x')));
      final errors = <Object>[];
      final events = <List<Spot>>[];

      final sub = repository(remote: remote)
          .watchFeed(limit: 10)
          .listen(events.add, onError: errors.add);
      await pumpEventQueue();
      await sub.cancel();

      expect(events.single.single.id, fakeSpot.id);
      expect(errors, isEmpty);
    });

    test('does not overwrite a spot waiting for sync', () async {
      final local = fakeSpot.copyWith(title: 'Local edit', isPendingSync: true);
      await cache(local);
      await publish(fakeSpot);

      final sub = repository().watchFeed(limit: 10).listen((_) {});
      await pumpEventQueue();
      await sub.cancel();

      final row = (await db.spotDao.getAll()).single;
      expect(row.title, 'Local edit');
    });
  });

  group('watchSpot', () {
    test('emits the server version of a spot', () async {
      await publish(fakeSpot);

      await expectLater(
        repository().watchSpot(fakeSpot.id).map((s) => s?.title),
        emitsThrough(fakeSpot.title),
      );
    });

    test(
      'keeps the cached spot and local photos when Firestore is offline',
      () async {
        final local = fakeSpot.copyWith(
          photoUrls: [],
          localPhotoPaths: ['/tmp/cached-spot-photo.jpg'],
        );
        await cache(local);
        final remote = _MockRemote();
        when(() => remote.watchById(local.id)).thenAnswer(
          (_) => Stream.error(
            FirebaseException(plugin: 'firestore', code: 'unavailable'),
          ),
        );
        final events = <Spot?>[];
        final errors = <Object>[];
        final subscription = repository(remote: remote)
            .watchSpot(local.id)
            .listen(events.add, onError: errors.add);
        await pumpEventQueue();
        await subscription.cancel();

        expect(events.single?.title, local.title);
        expect(events.single?.localPhotoPaths, local.localPhotoPaths);
        expect(errors, isEmpty);
      },
    );

    test('removes a cached spot deleted on the server', () async {
      await cache(fakeSpot);

      await expectLater(
        repository().watchSpot(fakeSpot.id),
        emitsInOrder([isNotNull, isNull]),
      );
    });
  });

  test('watchByAuthor reads the author spots from the cache', () async {
    final mine = fakeSpots.where((s) => s.authorId == fakeSpot.authorId);
    for (final spot in mine) {
      await publish(spot);
    }

    await expectLater(
      repository().watchByAuthor(fakeSpot.authorId).map((s) => s.length),
      emitsThrough(mine.length),
    );
  });

  group('getNearby', () {
    // Every demo spot is in central Paris, a few km from the Louvre;
    // Versailles is ~17 km away.
    const louvre = GeoPosition(48.8606, 2.3376);
    final versailles = fakeSpot.copyWith(
      id: 'versailles',
      lat: 48.8049,
      lng: 2.1204,
    );

    test('getNearby uses local haversine filter when offline', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      await cache(fakeSpots[0]);
      await cache(versailles);

      final result = await repository().getNearby(center: louvre, radiusKm: 5);

      expect(ids((result as Success<List<Spot>>).value), [fakeSpots[0].id]);
    });

    test('online, queries firestore and caches the results', () async {
      await publish(fakeSpots[0]);
      await publish(versailles);

      final result = await repository().getNearby(center: louvre, radiusKm: 5);

      expect(ids((result as Success<List<Spot>>).value), [fakeSpots[0].id]);
      expect((await db.spotDao.getAll()).single.id, fakeSpots[0].id);
    });

    test('falls back to the cache when firestore fails', () async {
      final remote = _MockRemote();
      when(
        () => remote.fetchWithin(
          lat: any(named: 'lat'),
          lng: any(named: 'lng'),
          radiusKm: any(named: 'radiusKm'),
        ),
      ).thenThrow(FirebaseException(plugin: 'x', code: 'unavailable'));
      await cache(fakeSpots[0]);

      final result = await repository(remote: remote)
          .getNearby(center: louvre, radiusKm: 5);

      expect(ids((result as Success<List<Spot>>).value), [fakeSpots[0].id]);
    });

    test('sorts results nearest first', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      for (final spot in fakeSpots) {
        await cache(spot);
      }

      final result = await repository().getNearby(center: louvre, radiusKm: 50);
      final spots = (result as Success<List<Spot>>).value;
      final distances = [
        for (final s in spots) haversineKm(louvre, s.position),
      ];

      expect(distances, orderedEquals([...distances]..sort()));
    });
  });

  group('delete', () {
    test('removes the spot from firestore and from the cache', () async {
      await publish(fakeSpot);
      await cache(fakeSpot);

      final result = await repository().delete(fakeSpot.id);

      expect(result, isA<Success<void>>());
      final doc = await firestore.collection('spots').doc(fakeSpot.id).get();
      expect(doc.exists, isFalse);
      expect(await db.spotDao.getAll(), isEmpty);
    });

    test('delete maps permission-denied to PermissionFailure', () async {
      final remote = _MockRemote();
      when(() => remote.delete(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      await cache(fakeSpot);

      final result = await repository(remote: remote).delete(fakeSpot.id);

      expect((result as Err).failure, isA<PermissionFailure>());
      // Refused by the server: the spot stays in the cache.
      expect(await db.spotDao.getAll(), hasLength(1));
    });

    test('maps unavailable to NetworkFailure', () async {
      final remote = _MockRemote();
      when(() => remote.delete(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );

      final result = await repository(remote: remote).delete('x');

      expect((result as Err).failure, isA<NetworkFailure>());
    });

    test('refuses to delete offline', () async {
      when(() => connectivity.isOnline).thenAnswer((_) async => false);
      await publish(fakeSpot);

      final result = await repository().delete(fakeSpot.id);

      expect((result as Err).failure, isA<NetworkFailure>());
      final doc = await firestore.collection('spots').doc(fakeSpot.id).get();
      expect(doc.exists, isTrue);
    });
  });
}

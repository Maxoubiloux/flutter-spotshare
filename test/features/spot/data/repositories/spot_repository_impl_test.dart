import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/data/repositories/spot_repository_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

class _MockRemote extends Mock implements SpotRemoteDataSource {}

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
}

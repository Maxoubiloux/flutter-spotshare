import 'package:drift/native.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/sync/data/cache_purge_service.dart';
import 'package:spotshare/features/sync/data/image_precache_service.dart';

import '../../../helpers/fixtures.dart';

class _MockCache extends Mock implements BaseCacheManager {}

void main() {
  group('CachePurgeService', () {
    late AppDatabase db;
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final old = fixedNow.subtract(const Duration(days: 31));
      await db.spotDao.upsert(fakeSpot.copyWith(id: 'old').toCompanion(old));
      await db.spotDao.upsert(
        fakeSpot.copyWith(id: 'favorite').toCompanion(old),
      );
      await db.spotDao.upsert(
        fakeSpot.copyWith(id: 'pending', isPendingSync: true).toCompanion(old),
      );
      await db.spotDao.upsert(
        fakeSpot.copyWith(id: 'recent').toCompanion(fixedNow),
      );
    });
    tearDown(() => db.close());

    Future<Set<String>> remaining() async => {
      for (final row in await db.spotDao.getAll()) row.id,
    };

    test('removes old spots except favourites and pending ones', () async {
      await CachePurgeService(
        db.spotDao,
        favoriteIds: () async => {'favorite'},
        clock: () => fixedNow,
      ).purge();
      expect(await remaining(), {'favorite', 'pending', 'recent'});
    });

    test('removes nothing when the favourites are unknown', () async {
      await CachePurgeService(
        db.spotDao,
        favoriteIds: () async => throw Exception('offline'),
        clock: () => fixedNow,
      ).purge();
      expect(await remaining(), hasLength(4));
    });
  });

  test('ImagePrecacheService stops quietly when offline', () async {
    final cache = _MockCache();
    when(() => cache.getSingleFile(any())).thenThrow(Exception('offline'));
    await ImagePrecacheService(cache).precache(fakeSpots);
    verify(() => cache.getSingleFile(fakeSpot.thumbUrl!)).called(1);
  });
}

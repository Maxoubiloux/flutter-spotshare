import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spotshare/core/database/app_database.dart';

SpotsTableCompanion _spot(
  String id, {
  String category = 'cafe',
  String title = 'Title',
  DateTime? createdAt,
  DateTime? cachedAt,
  bool isPendingSync = false,
}) {
  final date = createdAt ?? DateTime(2026, 1, 1);
  return SpotsTableCompanion.insert(
    id: id,
    authorId: 'u1',
    authorName: 'Alice',
    title: title,
    description: 'Description',
    category: category,
    tags: const [],
    address: '1 rue de Paris',
    lat: 48.85,
    lng: 2.35,
    geohash: 'u09tvw',
    photoUrls: const [],
    isPendingSync: Value(isPendingSync),
    createdAt: date,
    updatedAt: date,
    cachedAt: cachedAt ?? date,
  );
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('watchLatest', () {
    test('watchLatest returns spots ordered by createdAt desc', () async {
      await db.spotDao.upsert(_spot('old', createdAt: DateTime(2026, 1, 1)));
      await db.spotDao.upsert(_spot('new', createdAt: DateTime(2026, 3, 1)));
      await db.spotDao.upsert(_spot('mid', createdAt: DateTime(2026, 2, 1)));

      final spots = await db.spotDao.watchLatest(limit: 10).first;

      expect(spots.map((s) => s.id), ['new', 'mid', 'old']);
    });

    test('watchLatest filters by category', () async {
      await db.spotDao.upsert(_spot('c1', category: 'cafe'));
      await db.spotDao.upsert(_spot('p1', category: 'park'));

      final spots = await db.spotDao
          .watchLatest(limit: 10, category: 'park')
          .first;

      expect(spots.map((s) => s.id), ['p1']);
    });
  });

  group('upsertAll', () {
    test('upsertAll does not overwrite a pending local spot', () async {
      await db.spotDao.upsert(
        _spot('s1', title: 'Local edit', isPendingSync: true),
      );

      await db.spotDao.upsertAll([
        _spot('s1', title: 'Server version'),
        _spot('s2', title: 'New from server'),
      ]);

      final spots = await db.spotDao.getAll();
      final byId = {for (final s in spots) s.id: s};
      expect(byId['s1']!.title, 'Local edit');
      expect(byId['s1']!.isPendingSync, isTrue);
      expect(byId['s2']!.title, 'New from server');
    });
  });

  group('purgeOlderThan', () {
    test('purgeOlderThan keeps listed ids', () async {
      final old = DateTime(2026, 1, 1);
      await db.spotDao.upsert(_spot('old', cachedAt: old));
      await db.spotDao.upsert(_spot('favorite', cachedAt: old));
      await db.spotDao.upsert(
        _spot('pending', cachedAt: old, isPendingSync: true),
      );
      await db.spotDao.upsert(_spot('recent', cachedAt: DateTime(2026, 6, 1)));

      final deleted = await db.spotDao.purgeOlderThan(
        DateTime(2026, 3, 1),
        keepIds: {'favorite'},
      );

      final ids = (await db.spotDao.getAll()).map((s) => s.id);
      expect(deleted, 1);
      expect(ids, unorderedEquals(['favorite', 'pending', 'recent']));
    });
  });
}

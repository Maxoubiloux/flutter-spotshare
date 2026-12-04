import 'package:drift/drift.dart';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/spots_table.dart';

part 'spot_dao.g.dart';

/// Queries on the local `spots` table.
@DriftAccessor(tables: [SpotsTable])
class SpotDao extends DatabaseAccessor<AppDatabase> with _$SpotDaoMixin {
  SpotDao(super.attachedDatabase);

  /// Most recent spots first, optionally restricted to one category.
  Stream<List<SpotRow>> watchLatest({required int limit, String? category}) {
    final query = select(spotsTable);
    if (category != null) {
      query.where((s) => s.category.equals(category));
    }
    query
      ..orderBy([(s) => OrderingTerm.desc(s.createdAt)])
      ..limit(limit);
    return query.watch();
  }

  Stream<SpotRow?> watchById(String id) =>
      (select(spotsTable)..where((s) => s.id.equals(id))).watchSingleOrNull();

  Stream<List<SpotRow>> watchByAuthor(String authorId) =>
      (select(spotsTable)
            ..where((s) => s.authorId.equals(authorId))
            ..orderBy([(s) => OrderingTerm.desc(s.createdAt)]))
          .watch();

  Future<List<SpotRow>> getAll() => select(spotsTable).get();

  /// Writes spots coming from the server. A local row still waiting for sync
  /// (`isPendingSync = true`) is skipped: the user's offline change must not
  /// be lost because of a refresh.
  Future<void> upsertAll(List<SpotsTableCompanion> rows) {
    return transaction(() async {
      final ids = rows.map((r) => r.id.value).toList();
      final pendingIds =
          await (selectOnly(spotsTable)
                ..addColumns([spotsTable.id])
                ..where(
                  spotsTable.id.isIn(ids) &
                      spotsTable.isPendingSync.equals(true),
                ))
              .map((row) => row.read(spotsTable.id)!)
              .get();
      final pending = pendingIds.toSet();
      final toWrite = rows.where((r) => !pending.contains(r.id.value));
      await batch((b) => b.insertAllOnConflictUpdate(spotsTable, toWrite));
    });
  }

  /// Local write made by the user: always applied.
  Future<void> upsert(SpotsTableCompanion row) =>
      into(spotsTable).insertOnConflictUpdate(row);

  /// Called once the spot is saved on the server: real photo URLs replace the
  /// local files and the "pending" badge disappears.
  Future<void> markSynced(
    String id, {
    required List<String> photoUrls,
    String? thumbUrl,
  }) {
    return (update(spotsTable)..where((s) => s.id.equals(id))).write(
      SpotsTableCompanion(
        photoUrls: Value(photoUrls),
        thumbUrl: Value(thumbUrl),
        localPhotoPaths: const Value([]),
        isPendingSync: const Value(false),
      ),
    );
  }

  Future<int> deleteById(String id) =>
      (delete(spotsTable)..where((s) => s.id.equals(id))).go();

  /// Removes cached spots older than [limit], except [keepIds] (e.g.
  /// favorites) and spots still waiting for sync.
  Future<int> purgeOlderThan(DateTime limit, {required Set<String> keepIds}) {
    return (delete(spotsTable)..where(
          (s) =>
              s.cachedAt.isSmallerThanValue(limit) &
              s.id.isNotIn(keepIds) &
              s.isPendingSync.equals(false),
        ))
        .go();
  }
}

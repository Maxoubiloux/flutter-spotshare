import 'package:drift/drift.dart';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/pending_ops_table.dart';

part 'outbox_dao.g.dart';

/// Queries on the `pending_ops` outbox.
@DriftAccessor(tables: [PendingOpsTable])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.attachedDatabase);

  Future<void> enqueue(PendingOpsTableCompanion op) =>
      into(pendingOpsTable).insert(op);

  /// Ops ready to run at [now] (never failed, or backoff delay elapsed),
  /// oldest first so that writes are replayed in the order the user made them.
  Future<List<PendingOpRow>> nextBatch(DateTime now) {
    return (select(pendingOpsTable)
          ..where(
            (o) =>
                o.nextAttemptAt.isNull() |
                o.nextAttemptAt.isSmallerOrEqualValue(now),
          )
          ..orderBy([(o) => OrderingTerm.asc(o.createdAt)]))
        .get();
  }

  /// Number of ops still waiting, for the "pending sync" indicator.
  Stream<int> watchPendingCount() {
    final count = countAll();
    return (selectOnly(
      pendingOpsTable,
    )..addColumns([count])).map((row) => row.read(count)!).watchSingle();
  }

  Future<void> remove(String id) =>
      (delete(pendingOpsTable)..where((o) => o.id.equals(id))).go();

  /// Records a failed attempt: increments `attempts` in SQL and schedules
  /// the next try at [nextAttemptAt].
  Future<void> markFailed(
    String id, {
    required String error,
    required DateTime nextAttemptAt,
  }) {
    return (update(pendingOpsTable)..where((o) => o.id.equals(id))).write(
      PendingOpsTableCompanion.custom(
        attempts: pendingOpsTable.attempts + const Constant(1),
        lastError: Variable(error),
        nextAttemptAt: Variable(nextAttemptAt),
      ),
    );
  }
}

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

  Future<List<PendingOpRow>> getAll() => _oldestFirst().get();

  Stream<List<PendingOpRow>> watchAll() => _oldestFirst().watch();

  /// The order in which the user acted. Dates are stored in seconds: within
  /// the same second (like then unlike), the insertion order (`rowid`)
  /// decides.
  SimpleSelectStatement<$PendingOpsTableTable, PendingOpRow> _oldestFirst() =>
      select(pendingOpsTable)..orderBy([
        (o) => OrderingTerm.asc(o.createdAt),
        (o) => OrderingTerm.asc(o.rowId),
      ]);

  Future<void> remove(String id) =>
      (delete(pendingOpsTable)..where((o) => o.id.equals(id))).go();

  /// Saves the outcome of a try. Without [nextAttemptAt], it can run now.
  Future<void> setAttempt(
    String id, {
    required int attempts,
    String? error,
    DateTime? nextAttemptAt,
  }) => (update(pendingOpsTable)..where((o) => o.id.equals(id))).write(
    PendingOpsTableCompanion(
      attempts: Value(attempts),
      lastError: Value(error),
      nextAttemptAt: Value(nextAttemptAt),
    ),
  );

  /// Makes every op ready to run now.
  Future<void> clearDelays() =>
      update(pendingOpsTable)
          .write(const PendingOpsTableCompanion(nextAttemptAt: Value(null)));
}

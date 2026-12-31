import 'package:drift/drift.dart';
import 'package:spotshare/core/database/pending_op_type.dart';

export 'package:spotshare/core/database/pending_op_type.dart';

/// Outbox: every user write is saved here first, then replayed in
/// `createdAt` order by the sync service once online.
@DataClassName('PendingOpRow')
class PendingOpsTable extends Table {
  @override
  String get tableName => 'pending_ops';

  /// Client-generated uuid of the operation.
  TextColumn get id => text()();
  TextColumn get type => textEnum<PendingOpType>()();

  /// Id of the entity concerned (usually the spot id).
  TextColumn get entityId => text()();

  /// Operation data encoded as JSON text.
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  /// Retry date after a failure (exponential backoff); null = run now.
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

import 'package:drift/drift.dart';

/// Kinds of writes that can be deferred until the network is back.
/// Stored by name (`textEnum`), so new values must be appended, never renamed.
enum PendingOpType { createSpot, updateSpot, toggleLike, addComment, rateSpot }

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

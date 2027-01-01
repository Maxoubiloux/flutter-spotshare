import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/data/repositories/outbox_repository_impl.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

import 'fixtures.dart';

/// Real outbox on the in-memory [db].
OutboxRepositoryImpl testOutbox(
  AppDatabase db, {
  String? Function()? currentUid,
  DateTime Function()? clock,
}) => OutboxRepositoryImpl(
  db.outboxDao,
  currentUid: currentUid ?? () => 'u1',
  clock: clock ?? () => fixedNow,
);

/// Writer on the real outbox; op ids are `op-0`, `op-1`...
OfflineWriter testWriter(
  AppDatabase db, {
  bool Function()? isOnline,
  String uid = 'u1',
}) {
  var count = 0;
  return OfflineWriter(
    outbox: testOutbox(db, currentUid: () => uid),
    isOnline: () async => isOnline?.call() ?? true,
    requestSync: () {},
    newId: () => 'op-${count++}',
    clock: () => fixedNow,
  );
}

PendingOp testOp(
  String id, {
  PendingOpType type = PendingOpType.toggleLike,
  String entityId = 'spot',
  String uid = 'u1',
  Map<String, Object?> payload = const {},
  int attempts = 0,
  DateTime? createdAt,
}) => PendingOp(
  id: id,
  type: type,
  entityId: entityId,
  uid: uid,
  payload: payload,
  attempts: attempts,
  createdAt: createdAt ?? fixedNow,
);

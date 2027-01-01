import 'dart:convert';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/daos/outbox_dao.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

/// [OutboxRepository] on the `pending_ops` table of Drift.
class OutboxRepositoryImpl implements OutboxRepository {
  const OutboxRepositoryImpl(
    this._dao, {
    required this.currentUid,
    required this.clock,
  });

  /// JSON key of the author, stored next to the payload.
  static const _uidKey = 'uid';

  final OutboxDao _dao;

  /// Uid of the signed-in user, or `null` when signed out. Read at call
  /// time: two accounts can share the device.
  final String? Function() currentUid;
  final DateTime Function() clock;

  @override
  Future<void> enqueue(PendingOp op) => _dao.enqueue(
    PendingOpsTableCompanion.insert(
      id: op.id,
      type: op.type,
      entityId: op.entityId,
      payload: jsonEncode({...op.payload, _uidKey: op.uid}),
      createdAt: op.createdAt,
    ),
  );

  @override
  Future<PendingOp?> next(DateTime now) async {
    for (final row in await _dao.getAll()) {
      final op = _toEntity(row);
      if (op.uid != currentUid() || op.hasFailed) continue;
      final notBefore = row.nextAttemptAt;
      final mustWait = notBefore != null && notBefore.isAfter(now);
      return mustWait ? null : op;
    }
    return null;
  }

  @override
  Future<bool> hasOpsFor(String entityId) async =>
      _mine(await _dao.getAll()).any((op) => op.entityId == entityId);

  @override
  Stream<List<PendingOp>> watchOps() => _dao.watchAll().map(_mine);

  @override
  Future<void> remove(String id) => _dao.remove(id);

  @override
  Future<void> reschedule(
    String id, {
    required String error,
    required int attempts,
  }) => _dao.setAttempt(
    id,
    attempts: attempts,
    error: error,
    nextAttemptAt: clock().add(PendingOp.backoff(attempts)),
  );

  @override
  Future<void> markFailed(String id, {required String error}) =>
      _dao.setAttempt(id, attempts: PendingOp.failedForGood, error: error);

  @override
  Future<void> retry(String id) => _dao.setAttempt(id, attempts: 0);

  @override
  Future<void> clearDelays() => _dao.clearDelays();

  List<PendingOp> _mine(List<PendingOpRow> rows) {
    final uid = currentUid();
    return [
      for (final op in rows.map(_toEntity))
        if (op.uid == uid) op,
    ];
  }

  static PendingOp _toEntity(PendingOpRow row) {
    final payload = jsonDecode(row.payload) as Map<String, Object?>;
    final uid = payload.remove(_uidKey) as String? ?? '';
    return PendingOp(
      id: row.id,
      type: row.type,
      entityId: row.entityId,
      uid: uid,
      payload: payload,
      attempts: row.attempts,
      lastError: row.lastError,
      createdAt: row.createdAt,
    );
  }
}

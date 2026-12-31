// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Queue of the actions made offline ("outbox"). Only the actions of the
/// signed-in user are visible.
abstract interface class OutboxRepository {
  Future<void> enqueue(PendingOp op);

  /// The oldest action to send, or `null` when there is none **or** when it
  /// must still wait after a failure. The following ones then wait too: a
  /// like cannot be sent before the creation of its spot.
  Future<PendingOp?> next(DateTime now);

  /// Whether an action on [entityId] is queued: a new one must then queue
  /// behind it to keep the order.
  Future<bool> hasOpsFor(String entityId);

  /// Every action, oldest first, refused ones included.
  Stream<List<PendingOp>> watchOps();

  Future<void> remove(String id);

  /// Temporary failure: next try after an exponential delay.
  Future<void> reschedule(
    String id, {
    required String error,
    required int attempts,
  });

  /// Refused by the server: kept, but not sent again until [retry].
  Future<void> markFailed(String id, {required String error});

  Future<void> retry(String id);

  /// The network is back: no need to wait any longer.
  Future<void> clearDelays();
}

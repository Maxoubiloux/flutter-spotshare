import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

/// Sends a like, comment or review now, or queues it when offline.
class OfflineWriter {
  const OfflineWriter({
    required this.outbox,
    required this.isOnline,
    required this.requestSync,
    required this.newId,
    required this.clock,
  });

  final OutboxRepository outbox;
  final Future<bool> Function() isOnline;
  final void Function() requestSync;
  final String Function() newId;
  final DateTime Function() clock;

  /// [send] writes to Firestore; [payload] is what the matching `OpHandler`
  /// needs to do the same later.
  Future<Result<void>> write({
    required PendingOpType type,
    required String spotId,
    required String uid,
    required Map<String, Object?> payload,
    required Future<void> Function() send,
  }) async {
    // An earlier action on this spot is still queued (maybe its creation):
    // this one must not overtake it.
    final mustQueue = !await isOnline() || await outbox.hasOpsFor(spotId);
    if (!mustQueue) {
      try {
        await send().timeout(networkTimeout);
        return const Success(null);
      } catch (error) {
        final failure = failureFrom(error);
        if (failure is! NetworkFailure) return Err(failure);
        // The network dropped during the write: queue it.
      }
    }
    await outbox.enqueue(
      PendingOp(
        id: newId(),
        type: type,
        entityId: spotId,
        uid: uid,
        payload: payload,
        createdAt: clock(),
      ),
    );
    requestSync();
    return const Success(null);
  }
}

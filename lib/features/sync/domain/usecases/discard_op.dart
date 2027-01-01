// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

/// Gives up an action refused by the server and undoes its local effect.
class DiscardOp {
  const DiscardOp(this._outbox, this._spots, this._media);

  final OutboxRepository _outbox;
  final SpotRepository _spots;
  final MediaRepository _media;

  Future<void> call(PendingOp op) async {
    switch (op.type) {
      case PendingOpType.createSpot:
        // The spot will never exist: neither will its likes or comments.
        final ops = await _outbox.watchOps().first;
        for (final other in ops.where((o) => o.entityId == op.entityId)) {
          await _outbox.remove(other.id);
        }
        await _discardSpot(op.entityId, neverPublished: true);
      case PendingOpType.updateSpot:
        await _outbox.remove(op.id);
        await _discardSpot(op.entityId, neverPublished: false);
      case PendingOpType.toggleLike:
      case PendingOpType.addComment:
      case PendingOpType.rateSpot:
        // Only visible through the queue: removing the op is enough.
        await _outbox.remove(op.id);
    }
  }

  Future<void> _discardSpot(String id, {required bool neverPublished}) async {
    final photos = await _spots.discardLocalChanges(
      id,
      neverPublished: neverPublished,
    );
    for (final path in photos) {
      await _media.deleteLocal(path);
    }
  }
}

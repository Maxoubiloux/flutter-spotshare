// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

/// Sends again an action refused by the server.
class RetryOp {
  const RetryOp(this._outbox, {required this.requestSync});

  final OutboxRepository _outbox;
  final void Function() requestSync;

  Future<void> call(PendingOp op) async {
    await _outbox.retry(op.id);
    requestSync();
  }
}

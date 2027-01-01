import 'package:firebase_core/firebase_core.dart';
import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Sends one kind of pending action to the server.
///
/// [run] must be **idempotent**: the app may be killed after the write but
/// before the action leaves the queue, and the action is then sent again.
/// Any error is thrown; `SyncService` decides what to do with it.
abstract interface class OpHandler {
  Future<void> run(PendingOp op);
}

/// Creates a document once, however many times it is called.
///
/// Our security rules refuse to overwrite a spot, a like or a comment, so
/// writing it again would be a permission error: check first. The second
/// check covers a write sent by an earlier try that arrived meanwhile.
Future<void> writeOnce({
  required Future<bool> Function() exists,
  required Future<void> Function() write,
}) async {
  if (await exists().timeout(networkTimeout)) return;
  try {
    await write().timeout(networkTimeout);
  } on FirebaseException catch (e) {
    final alreadyWritten =
        e.code == 'permission-denied' && await exists().timeout(networkTimeout);
    if (!alreadyWritten) rethrow;
  }
}

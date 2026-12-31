import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

/// Sends the queued actions, oldest first and one at a time.
///
/// Runs when the network comes back, when the app returns to the foreground
/// and after each local write; retries by itself after a network failure.
class SyncService {
  SyncService({
    required this.outbox,
    required this.handlers,
    required this.isOnline,
    required this.clock,
    required this.currentUid,
  });

  /// An unexpected error may be temporary, but is not retried forever.
  static const maxUnknownAttempts = 5;

  /// Some networks come back without any system event (Wi-Fi box restarted).
  static const offlineCheck = Duration(seconds: 30);

  final OutboxRepository outbox;
  final Map<PendingOpType, OpHandler> handlers;
  final Future<bool> Function() isOnline;
  final DateTime Function() clock;
  final String? Function() currentUid;

  final _running = StreamController<bool>.broadcast();
  StreamSubscription<bool>? _onlineSub;
  Timer? _retryTimer;
  bool _isRunning = false;
  bool _runAgain = false;
  bool _disposed = false;

  /// Whether a synchronisation is running: current value, then changes.
  Stream<bool> get running => Stream.multi((listener) {
    listener.add(_isRunning);
    final sub = _running.stream.listen(listener.add);
    listener.onCancel = sub.cancel;
  });

  void start(Stream<bool> onlineChanges) {
    _onlineSub = onlineChanges.listen((online) {
      if (online) unawaited(retryNow());
    });
  }

  /// Forgets the delays of earlier failures, then synchronises.
  Future<void> retryNow() async {
    await outbox.clearDelays();
    await syncNow();
  }

  /// Never runs twice at once: a call made meanwhile asks for one more round,
  /// so that an action queued at the last moment is not forgotten.
  Future<void> syncNow() async {
    if (_disposed) return;
    if (_isRunning) {
      _runAgain = true;
      return;
    }
    _setRunning(true);
    try {
      do {
        _runAgain = false;
        await _sendAll();
      } while (_runAgain && !_disposed);
    } finally {
      _setRunning(false);
    }
  }

  Future<void> _sendAll() async {
    final uid = currentUid();
    if (uid == null || await outbox.next(clock()) == null) return;
    if (!await isOnline()) return _retryIn(offlineCheck);

    // Stops if the user signs out or changes during the loop.
    while (!_disposed && currentUid() == uid) {
      final op = await outbox.next(clock());
      if (op == null) return;
      final failure = await _send(op);
      switch (failure) {
        case null:
          await outbox.remove(op.id);
        case NetworkFailure():
          // The next actions would fail as well: stop here.
          return _reschedule(op, failure);
        case UnknownFailure() when op.attempts + 1 < maxUnknownAttempts:
          return _reschedule(op, failure);
        case AuthFailure():
          // Session expired: kept as is until the next sign-in.
          return;
        case UnknownFailure() ||
            PermissionFailure() ||
            NotFoundFailure() ||
            ValidationFailure():
          await outbox.markFailed(op.id, error: failure.message);
      }
    }
  }

  /// `null` on success.
  Future<Failure?> _send(PendingOp op) async {
    try {
      await handlers[op.type]!.run(op);
      return null;
    } catch (error) {
      return failureFrom(error);
    }
  }

  Future<void> _reschedule(PendingOp op, Failure failure) async {
    final attempts = op.attempts + 1;
    await outbox.reschedule(op.id, error: failure.message, attempts: attempts);
    _retryIn(PendingOp.backoff(attempts));
  }

  void _retryIn(Duration delay) {
    if (_disposed) return;
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => unawaited(syncNow()));
  }

  void _setRunning(bool value) {
    _isRunning = value;
    if (!_disposed) _running.add(value);
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _onlineSub?.cancel();
    await _running.close();
  }
}
